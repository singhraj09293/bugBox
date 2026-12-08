import 'app_user.dart';

abstract class AuthRepository {
  AppUser? get currentUser;
  Future<void> signInWithGoogle();
  Future<void> signOut();
}