import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  AppUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Future<void> signInWithGoogle() async {
    final googleUser = await GoogleSignIn.instance.authenticate();
    final credential =
        GoogleAuthProvider.credential(idToken: googleUser.authentication.idToken);
    await _auth.signInWithCredential(credential); // log in to Firebase
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  AppUser? _toUser(User? u) => u == null
      ? null
      : AppUser(uid: u.uid, name: u.displayName ?? '', email: u.email ?? '', photoUrl: u.photoURL);
}