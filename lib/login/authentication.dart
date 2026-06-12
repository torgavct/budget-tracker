import 'package:firebase_auth/firebase_auth.dart';


class Auth {
  // Firebase Auth-instans 
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Returnerar nuvarande inloggad användare
  User? get currentUser => _firebaseAuth.currentUser;

  // Stream som lyssnar på förändringar i inloggningsstatus
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Loggar in användare med email och lösenord
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
        email: email, password: password);
  }

  // Skapar ny användare med email och lösenord
  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  // Loggar ut nuvarande användare
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}