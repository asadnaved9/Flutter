import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import Stripe from "stripe";

admin.initializeApp();
const db = admin.firestore();
const stripe = new Stripe(process.env.STRIPE_SECRET_KEY as string, {
  apiVersion: "2024-06-20",
});

// ── Helper: Verify Firebase ID token ──────────────────────────────────────────
async function verifyToken(
  req: functions.https.Request
): Promise<admin.auth.DecodedIdToken> {
  const authHeader = req.headers.authorization;
  if (!authHeader?.startsWith("Bearer ")) {
    throw new Error("Unauthorized: No token provided.");
  }
  const idToken = authHeader.split("Bearer ")[1];
  return admin.auth().verifyIdToken(idToken);
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. CREATE STRIPE CHECKOUT SESSION
//    Called by Flutter app when user selects a plan.
//    Returns { clientSecret } for the Stripe PaymentSheet.
// ─────────────────────────────────────────────────────────────────────────────
export const createStripeCheckout = functions.https.onRequest(
  async (req, res) => {
    res.set("Access-Control-Allow-Origin", "*");
    if (req.method === "OPTIONS") {
      res.set("Access-Control-Allow-Headers", "Authorization, Content-Type");
      res.status(204).send("");
      return;
    }

    try {
      const decoded = await verifyToken(req);
      const { memberId, priceId } = req.body;

      if (!memberId || !priceId) {
        res.status(400).json({ error: "memberId and priceId are required." });
        return;
      }

      // Fetch or create Stripe Customer
      const userDoc = await db.collection("users").doc(decoded.uid).get();
      let stripeCustomerId: string = userDoc.data()?.stripeCustomerId;

      if (!stripeCustomerId) {
        const customer = await stripe.customers.create({
          email: userDoc.data()?.email,
          name: userDoc.data()?.fullName,
          metadata: { firebaseUid: decoded.uid },
        });
        stripeCustomerId = customer.id;
        await db.collection("users").doc(decoded.uid).update({
          stripeCustomerId,
        });
      }

      // Create Subscription with Payment Intent
      const subscription = await stripe.subscriptions.create({
        customer: stripeCustomerId,
        items: [{ price: priceId }],
        payment_behavior: "default_incomplete",
        payment_settings: {
          save_default_payment_method: "on_subscription",
        },
        expand: ["latest_invoice.payment_intent"],
      });

      const invoice = subscription.latest_invoice as Stripe.Invoice;
      const paymentIntent = invoice.payment_intent as Stripe.PaymentIntent;

      res.status(200).json({
        clientSecret: paymentIntent.client_secret,
        subscriptionId: subscription.id,
      });
    } catch (err: any) {
      functions.logger.error("createStripeCheckout error:", err);
      res.status(500).json({ error: err.message });
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// 2. STRIPE WEBHOOK HANDLER
//    Listens for Stripe events and updates Firestore accordingly.
//    IMPORTANT: Register this URL in the Stripe Dashboard → Webhooks.
// ─────────────────────────────────────────────────────────────────────────────
export const stripeWebhook = functions.https.onRequest(async (req, res) => {
  const sig = req.headers["stripe-signature"] as string;
  const endpointSecret = process.env.STRIPE_WEBHOOK_SECRET as string;

  let event: Stripe.Event;
  try {
    event = stripe.webhooks.constructEvent(req.rawBody, sig, endpointSecret);
  } catch (err: any) {
    functions.logger.error("Webhook signature verification failed:", err);
    res.status(400).send(`Webhook Error: ${err.message}`);
    return;
  }

  try {
    switch (event.type) {
      case "invoice.payment_succeeded": {
        const invoice = event.data.object as Stripe.Invoice;
        await _handlePaymentSucceeded(invoice);
        break;
      }
      case "customer.subscription.deleted": {
        const sub = event.data.object as Stripe.Subscription;
        await _handleSubscriptionDeleted(sub);
        break;
      }
      case "customer.subscription.updated": {
        const sub = event.data.object as Stripe.Subscription;
        await _handleSubscriptionUpdated(sub);
        break;
      }
      case "invoice.payment_failed": {
        const invoice = event.data.object as Stripe.Invoice;
        await _handlePaymentFailed(invoice);
        break;
      }
    }
    res.status(200).json({ received: true });
  } catch (err: any) {
    functions.logger.error("Webhook handler error:", err);
    res.status(500).send("Internal error");
  }
});

async function _handlePaymentSucceeded(invoice: Stripe.Invoice) {
  const customerId = invoice.customer as string;
  const subscriptionId = invoice.subscription as string;

  // Find user by stripeCustomerId
  const usersSnap = await db
    .collection("users")
    .where("stripeCustomerId", "==", customerId)
    .limit(1)
    .get();
  if (usersSnap.empty) return;

  const userDoc = usersSnap.docs[0];
  const uid = userDoc.id;

  // Fetch subscription from Stripe for accurate dates
  const stripeSub = await stripe.subscriptions.retrieve(subscriptionId);
  const planId = stripeSub.items.data[0].price.id;
  const endDate = new Date(stripeSub.current_period_end * 1000);
  const startDate = new Date(stripeSub.current_period_start * 1000);

  const batch = db.batch();

  // Update users/{uid}.currentSubscription snapshot
  batch.update(db.collection("users").doc(uid), {
    isActive: true,
    currentSubscription: {
      planId,
      planName: stripeSub.items.data[0].price.nickname ?? "Plan",
      status: "active",
      startDate: admin.firestore.Timestamp.fromDate(startDate),
      endDate: admin.firestore.Timestamp.fromDate(endDate),
    },
  });

  // Upsert subscription document
  batch.set(
    db.collection("subscriptions").doc(subscriptionId),
    {
      subscriptionId,
      memberId: uid,
      planId,
      stripeSubscriptionId: subscriptionId,
      status: "active",
      startDate: admin.firestore.Timestamp.fromDate(startDate),
      endDate: admin.firestore.Timestamp.fromDate(endDate),
      autoRenew: true,
      amountPaid: invoice.amount_paid,
      currency: invoice.currency,
    },
    { merge: true }
  );

  await batch.commit();
  functions.logger.info(`Subscription activated for ${uid}`);
}

async function _handleSubscriptionDeleted(sub: Stripe.Subscription) {
  const customerId = sub.customer as string;
  const usersSnap = await db
    .collection("users")
    .where("stripeCustomerId", "==", customerId)
    .limit(1)
    .get();
  if (usersSnap.empty) return;

  const uid = usersSnap.docs[0].id;
  const batch = db.batch();

  batch.update(db.collection("users").doc(uid), {
    isActive: false,
    "currentSubscription.status": "canceled",
  });
  batch.update(db.collection("subscriptions").doc(sub.id), {
    status: "canceled",
  });

  await batch.commit();
  functions.logger.info(`Subscription canceled for ${uid}`);
}

async function _handleSubscriptionUpdated(sub: Stripe.Subscription) {
  const snap = await db
    .collection("subscriptions")
    .doc(sub.id)
    .get();
  if (!snap.exists) return;

  await snap.ref.update({ status: sub.status });
}

async function _handlePaymentFailed(invoice: Stripe.Invoice) {
  const subscriptionId = invoice.subscription as string;
  await db
    .collection("subscriptions")
    .doc(subscriptionId)
    .update({ status: "past_due" });
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. CANCEL SUBSCRIPTION
// ─────────────────────────────────────────────────────────────────────────────
export const cancelSubscription = functions.https.onRequest(
  async (req, res) => {
    res.set("Access-Control-Allow-Origin", "*");
    if (req.method === "OPTIONS") {
      res.status(204).send("");
      return;
    }
    try {
      await verifyToken(req);
      const { subscriptionId } = req.body;
      await stripe.subscriptions.cancel(subscriptionId);
      res.status(200).json({ canceled: true });
    } catch (err: any) {
      res.status(500).json({ error: err.message });
    }
  }
);

// ─────────────────────────────────────────────────────────────────────────────
// 4. SCHEDULED: DEACTIVATE EXPIRED MEMBERSHIPS (runs daily at midnight)
// ─────────────────────────────────────────────────────────────────────────────
export const deactivateExpiredMembers = functions.pubsub
  .schedule("every 24 hours")
  .onRun(async () => {
    const now = admin.firestore.Timestamp.now();

    const expiredSnap = await db
      .collection("users")
      .where("isActive", "==", true)
      .where("currentSubscription.endDate", "<", now)
      .where("currentSubscription.status", "==", "active")
      .get();

    const batch = db.batch();
    expiredSnap.docs.forEach((doc) => {
      batch.update(doc.ref, {
        isActive: false,
        "currentSubscription.status": "expired",
      });
    });

    await batch.commit();
    functions.logger.info(
      `Deactivated ${expiredSnap.size} expired memberships.`
    );
  });

// ─────────────────────────────────────────────────────────────────────────────
// 5. SCHEDULED: SEND EXPIRY REMINDER NOTIFICATIONS (runs daily)
// ─────────────────────────────────────────────────────────────────────────────
export const sendExpiryReminders = functions.pubsub
  .schedule("every 24 hours")
  .onRun(async () => {
    const threeDaysFromNow = new Date();
    threeDaysFromNow.setDate(threeDaysFromNow.getDate() + 3);

    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const endOfToday = new Date();
    endOfToday.setHours(23, 59, 59, 999);

    // Find members whose subscription ends in exactly 3 days
    const snap = await db
      .collection("users")
      .where("isActive", "==", true)
      .where(
        "currentSubscription.endDate",
        ">=",
        admin.firestore.Timestamp.fromDate(new Date(threeDaysFromNow.setHours(0, 0, 0, 0)))
      )
      .where(
        "currentSubscription.endDate",
        "<=",
        admin.firestore.Timestamp.fromDate(new Date(threeDaysFromNow.setHours(23, 59, 59, 999)))
      )
      .get();

    const notifications = snap.docs
      .filter((d) => d.data().fcmToken)
      .map((d) =>
        admin.messaging().send({
          token: d.data().fcmToken,
          notification: {
            title: "⏰ Membership expiring soon!",
            body: "Your FitCore membership expires in 3 days. Renew now to keep your streak!",
          },
          data: { type: "subscription_expiry" },
        })
      );

    await Promise.allSettled(notifications);
    functions.logger.info(`Sent expiry reminders to ${snap.size} members.`);
  });

// ─────────────────────────────────────────────────────────────────────────────
// 6. FIRESTORE TRIGGER: ON ATTENDANCE CHECK-IN → INCREMENT OCCUPANCY
// ─────────────────────────────────────────────────────────────────────────────
export const onAttendanceCreated = functions.firestore
  .document("users/{uid}/attendance/{attendanceId}")
  .onCreate(async (snap) => {
    const data = snap.data();
    const locationId = data.gymLocationId ?? "default";

    await db
      .collection("gym_locations")
      .doc(locationId)
      .update({
        currentOccupancy: admin.firestore.FieldValue.increment(1),
      });

    functions.logger.info(
      `Check-in recorded for ${snap.ref.parent.parent?.id}`
    );
  });
