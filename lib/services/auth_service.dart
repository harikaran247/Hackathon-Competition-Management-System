import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'prefs_service.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  static const _adminEmail = 'admin@hack.in';
  static const _adminPassword = 'admin123';

  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authState => _auth.authStateChanges();

  // ── Ensure Admin Exists ────────────────────────────────────────────────────
  static Future<void> ensureAdminExists() async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: _adminEmail,
        password: _adminPassword,
      );
      await _ensureAdminDoc(cred.user!.uid);
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'INVALID_LOGIN_CREDENTIALS') {
        try {
          final cred = await _auth.createUserWithEmailAndPassword(
            email: _adminEmail,
            password: _adminPassword,
          );
          await cred.user?.updateDisplayName('Admin');
          await _ensureAdminDoc(cred.user!.uid);
          await _auth.signOut();
          // ignore: avoid_print
          print('AuthService: admin account created successfully.');
        } catch (createErr) {
          // ignore: avoid_print
          print('AuthService: failed to create admin account: $createErr');
        }
      } else {
        // ignore: avoid_print
        print('AuthService.ensureAdminExists: ${e.code} - ${e.message}');
      }
    } catch (e) {
      // ignore: avoid_print
      print('AuthService.ensureAdminExists unexpected: $e');
    }
  }

  static Future<void> _ensureAdminDoc(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) {
      final admin = UserModel(
        uid: uid,
        name: 'Admin',
        email: _adminEmail,
        department: 'Administration',
        year: '',
        rollNumber: '',
        role: 'admin',
        createdAt: DateTime.now(),
      );
      await _db.collection('users').doc(uid).set(admin.toMap());
      // ignore: avoid_print
      print('AuthService: admin Firestore document created.');
    }
  }

  // ── Register ───────────────────────────────────────────────────────────────
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String department,
    required String year,
    String rollNumber = '',
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      await cred.user?.updateDisplayName(name);

      final user = UserModel(
        uid: cred.user!.uid,
        name: name,
        email: email.trim(),
        department: department,
        year: year,
        rollNumber: rollNumber,
        role: 'student',
        createdAt: DateTime.now(),
      );

      await _db.collection('users').doc(cred.user!.uid).set(user.toMap());

      await PrefsService.saveSession(
        uid: cred.user!.uid,
        name: name,
        email: email.trim(),
        dept: department,
        year: year,
        role: 'student',
        rollNumber: rollNumber,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      final msg = _authError(e.code);
      // ignore: avoid_print
      print('AuthService.register failed: ${e.code} - $msg');
      return msg;
    } catch (e) {
      // ignore: avoid_print
      print('AuthService.register unexpected error: $e');
      return e.toString();
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  static Future<String?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);

      final doc =
          await _db.collection('users').doc(cred.user!.uid).get();

      if (doc.exists) {
        final user = UserModel.fromMap(doc.data()!, doc.id);
        await PrefsService.saveSession(
          uid: user.uid,
          name: user.name,
          email: user.email,
          dept: user.department,
          year: user.year,
          role: user.role,
          photo: user.photoUrl,
          rollNumber: user.rollNumber,
        );
      } else {
        final firebaseUser = cred.user!;
        final inferredRole =
            firebaseUser.email == _adminEmail ? 'admin' : 'student';
        await PrefsService.saveSession(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? firebaseUser.email ?? '',
          email: firebaseUser.email ?? '',
          dept: '',
          year: '',
          role: inferredRole,
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      final msg = _authError(e.code);
      // ignore: avoid_print
      print('AuthService.login failed: ${e.code} - $msg');
      return msg;
    } catch (e) {
      // ignore: avoid_print
      print('AuthService.login unexpected error: $e');
      return e.toString();
    }
  }

  // ── Forgot Password ────────────────────────────────────────────────────────
  static Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e.code);
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    await _auth.signOut();
    await PrefsService.clearSession();
  }

  // ── Fetch User ─────────────────────────────────────────────────────────────
  static Future<UserModel?> fetchUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data()!, doc.id);
    } catch (_) {
      return null;
    }
  }

  static String _authError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'Email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Authentication failed. Try again.';
    }
  }
}
