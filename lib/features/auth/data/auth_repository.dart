import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../members/data/user_model.dart';

// ── Auth Failure ──────────────────────────────────────────────────────────────
class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  factory AuthFailure.fromFirebase(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return const AuthFailure('No account found with this email.');
      case 'wrong-password':
        return const AuthFailure('Incorrect password.');
      case 'email-already-in-use':
        return const AuthFailure('An account already exists with this email.');
      case 'invalid-email':
        return const AuthFailure('Please enter a valid email address.');
      case 'weak-password':
        return const AuthFailure(
            'Password must be at least 8 characters.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Please try again later.');
      case 'network-request-failed':
        return const AuthFailure('No internet connection. Please check your network.');
      default:
        return AuthFailure(e.message ?? 'Authentication failed.');
    }
  }
}

// ── Repository Interface ──────────────────────────────────────────────────────
abstract class AuthRepository {
  Stream<User?> get authStateChanges;
  User? get currentUser;

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  Future<UserModel> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<void> sendEmailVerification();

  Future<String> getUserRole(String uid);
}

// ── Repository Implementation ─────────────────────────────────────────────────
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  // ── Sign In ────────────────────────────────────────────────────────────────
  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _fetchOrCreateUserProfile(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebase(e);
    }
  }

  // ── Register ───────────────────────────────────────────────────────────────
  @override
  Future<UserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user!.updateDisplayName(fullName);

      final user = UserModel(
        uid: credential.user!.uid,
        fullName: fullName,
        email: email,
        joinDate: DateTime.now(),
        role: AppConstants.roleMember,
      );

      await _firestore
          .collection(AppConstants.colUsers)
          .doc(user.uid)
          .set(user.toJson());

      // Send email verification
      await credential.user!.sendEmailVerification();

      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebase(e);
    }
  }

  // ── Google Sign-In ─────────────────────────────────────────────────────────
  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const AuthFailure('Sign-in cancelled.');

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return _fetchOrCreateUserProfile(
        userCredential.user!,
        displayName: googleUser.displayName,
        photoUrl: googleUser.photoUrl,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebase(e);
    }
  }

  // ── Password Reset ─────────────────────────────────────────────────────────
  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebase(e);
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  @override
  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  @override
  Future<String> getUserRole(String uid) async {
    final doc =
        await _firestore.collection(AppConstants.colUsers).doc(uid).get();
    return doc.data()?['role'] as String? ?? AppConstants.roleMember;
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Future<UserModel> _fetchOrCreateUserProfile(
    User firebaseUser, {
    String? displayName,
    String? photoUrl,
  }) async {
    final ref = _firestore
        .collection(AppConstants.colUsers)
        .doc(firebaseUser.uid);

    final doc = await ref.get();

    if (doc.exists) {
      return UserModel.fromJson(doc.data()!);
    }

    // First time Google sign-in: create Firestore profile
    final user = UserModel(
      uid: firebaseUser.uid,
      fullName: displayName ?? firebaseUser.displayName ?? 'Member',
      email: firebaseUser.email ?? '',
      avatarUrl: photoUrl ?? firebaseUser.photoURL,
      joinDate: DateTime.now(),
      role: AppConstants.roleMember,
    );

    await ref.set(user.toJson());
    return user;
  }
}
