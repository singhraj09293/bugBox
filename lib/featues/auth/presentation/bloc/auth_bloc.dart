import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc(this._repo) : super(AuthInitial()) {
    on<AuthStarted>((event, emit) {
      final user = _repo.currentUser;
      emit(user == null ? Unauthenticated() : Authenticated(user));
    });

    on<SignInRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await _repo.signInWithGoogle();
        final user = _repo.currentUser;
        emit(user == null ? const AuthFailure('Sign in failed') : Authenticated(user));
      } catch (_) {
        emit(const AuthFailure('Sign in was cancelled or failed. Please try again.'));
      }
    });

    on<SignOutRequested>((event, emit) async {
      await _repo.signOut();
      emit(Unauthenticated());
    });
  }
}