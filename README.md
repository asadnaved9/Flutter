# 🏋️ FitCore — Flutter + Firebase Gym Management App

A full-stack, production-ready gym management system built with **Flutter** (mobile) and **Firebase** (backend), featuring role-based access, a Stripe subscription engine, QR-code attendance, and diet plan management.

---

## 📁 Project Structure

```
gym_app/
├── lib/
│   ├── core/
│   │   ├── constants/      # Routes, app constants, go_router config
│   │   ├── theme/          # Dark theme, colors, typography (Outfit + Inter)
│   │   ├── utils/          # Dart extensions (DateTime, String, Context)
│   │   └── widgets/        # GradientButton, AppTextField (shared)
│   └── features/
│       ├── auth/           # Login, Register, ForgotPassword + Firebase Auth repo
│       ├── members/        # Dashboard, Profile, Member repository
│       ├── subscriptions/  # Plans page, Stripe PaymentSheet, billing history
│       ├── attendance/     # QR Scanner, check-in history, attendance repository
│       ├── diet_plans/     # Plan list, detail, assigned plans
│       └── admin/          # Dashboard (KPI + revenue chart), member list, live attendance
├── functions/              # Firebase Cloud Functions (TypeScript/Node.js)
│   └── src/index.ts        # Stripe checkout, webhook, scheduled jobs, triggers
└── firestore/
    └── firestore.rules     # Production security rules
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (≥ 3.3.0)
- [Firebase CLI](https://firebase.google.com/docs/cli)
- [Node.js](https://nodejs.org/) ≥ 20 (for Cloud Functions)
- A [Stripe](https://stripe.com) account

---

### Step 1 — Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com) → **Add Project**
2. Enable the following services:
   - **Authentication** → Email/Password + Google Sign-In
   - **Firestore** (Native mode, region: `asia-south1` for India)
   - **Cloud Functions**
   - **Cloud Storage**
   - **Cloud Messaging (FCM)**

---

### Step 2 — Connect Flutter to Firebase

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# From gym_app/ directory:
flutterfire configure
```

This generates `lib/firebase_options.dart`. Then uncomment in `main.dart`:
```dart
import 'firebase_options.dart';
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

---

### Step 3 — Install Flutter dependencies

```bash
cd gym_app
flutter pub get

# Generate freezed models + Riverpod providers
dart run build_runner build --delete-conflicting-outputs
```

---

### Step 4 — Configure Stripe

1. Get your **Publishable Key** from [Stripe Dashboard → Developers](https://dashboard.stripe.com/apikeys)
2. Replace in `lib/core/constants/app_constants.dart`:
   ```dart
   static const stripePublishableKey = 'pk_test_YOUR_KEY_HERE';
   static const functionsBaseUrl = 'https://us-central1-YOUR_PROJECT_ID.cloudfunctions.net';
   ```
3. Add **subscription plans** in Stripe Dashboard → Products → Add product
   - Note each `price_XXXX` ID — add these to Firestore `subscription_plans` collection

---

### Step 5 — Deploy Cloud Functions

```bash
cd gym_app/functions
npm install

# Set environment secrets
firebase functions:secrets:set STRIPE_SECRET_KEY
firebase functions:secrets:set STRIPE_WEBHOOK_SECRET

# Deploy
firebase deploy --only functions
```

4. Register the webhook URL in Stripe Dashboard → Webhooks:
   ```
   https://us-central1-YOUR_PROJECT_ID.cloudfunctions.net/stripeWebhook
   ```
   Events to listen for:
   - `invoice.payment_succeeded`
   - `customer.subscription.deleted`
   - `customer.subscription.updated`
   - `invoice.payment_failed`

---

### Step 6 — Deploy Firestore Rules

```bash
firebase deploy --only firestore:rules
```

---

### Step 7 — Set Admin Role (Custom Claims)

Use the Firebase Admin SDK or a one-time script:
```javascript
// Run in Firebase Functions shell or Admin SDK
admin.auth().setCustomUserClaims('USER_UID_HERE', { role: 'admin' });
```

---

### Step 8 — Seed Gym Location QR Code

Create a document in Firestore `gym_locations/default`:
```json
{
  "name": "FitCore Main Branch",
  "address": "123 Fitness Street",
  "qrCodeValue": "default",
  "capacity": 100,
  "currentOccupancy": 0,
  "openHours": {}
}
```

Generate a QR code with value `"default"` and display it at reception.

---

### Step 9 — Run the App

```bash
cd gym_app
flutter run
```

---

## 🎨 Design System

| Token | Value |
|-------|-------|
| Primary | `#FF6B35` (energetic orange) |
| Accent | `#00D4AA` (teal) |
| Background | `#0D0D0D` (true dark) |
| Font (headings) | Outfit (Google Fonts) |
| Font (body) | Inter (Google Fonts) |

---

## 🔐 User Roles

| Role | Access |
|------|--------|
| `member` | Dashboard, QR check-in, diet plans, subscription management |
| `trainer` | + Assign diet plans to members, view member progress |
| `admin` | + Full member management, revenue analytics, broadcast notifications |

---

## 🏗️ Architecture

**Clean Architecture** with feature-first folder organisation:
- **Presentation**: Riverpod 2.x + go_router
- **Domain**: Use cases, repository interfaces, entities
- **Data**: Firebase implementations (Firestore, Auth, Storage)

---

## 📦 Key Packages

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `go_router` | Navigation + auth guards |
| `freezed` | Immutable data models |
| `flutter_stripe` | Stripe PaymentSheet |
| `mobile_scanner` | QR code scanning |
| `fl_chart` | Revenue analytics charts |
| `firebase_messaging` | Push notifications |

---

## 🧪 Testing

```bash
# Unit + widget tests
flutter test

# Integration tests
flutter test integration_test/

# Cloud Functions unit tests (Jest)
cd functions && npm test
```

---

## 📋 Firestore Collections Reference

| Collection | Document ID | Description |
|------------|-------------|-------------|
| `users` | Firebase Auth UID | Member profiles |
| `users/{uid}/attendance` | Auto | Check-in records |
| `users/{uid}/assigned_plans` | Auto | Trainer-assigned diet plans |
| `subscriptions` | Stripe Subscription ID | Billing history |
| `subscription_plans` | Custom | Plan catalog |
| `diet_plans` | Auto | Trainer-created meal templates |
| `gym_locations` | Custom | Branch info + QR values |
