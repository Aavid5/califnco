import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  /// [asDealer] creates the account with role "dealer" and status "pending".
  /// An admin must approve it from the Admin Panel before wholesale prices unlock.
  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
    required bool asDealer,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'role': asDealer ? 'dealer' : 'customer',
      'dealerStatus': asDealer ? 'pending' : 'none',
      'address': '',
      'fcmToken': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> signOut() => _auth.signOut();
}
