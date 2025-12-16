import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthInitial());

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());

    try {
      if (email.isEmpty || password.isEmpty) {
        emit(const AuthError('Please enter email and password'));
        return;
      }

      var result = await _authRepository.login(email, password);

      if (result['success'] == true) {
        emit(AuthAuthenticated(user: result['user'], token: result['token']));
      } else {
        String message = result['message'] ?? 'Login failed';
        emit(AuthError(message));
      }
    } catch (e) {
      emit(const AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<void> checkAuthStatus() async {
    emit(const AuthLoading());

    try {
      var authStatus = await _authRepository.checkAuthStatus();

      if (authStatus != null) {
        emit(
          AuthAuthenticated(
            user: authStatus['user'],
            token: authStatus['token'],
          ),
        );
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> logout() async {
    emit(const AuthLoading());

    try {
      await _authRepository.logout();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> refreshToken() async {
    try {
      String? newToken = await _authRepository.refreshToken();

      if (newToken != null && state is AuthAuthenticated) {
        var currentState = state as AuthAuthenticated;
        emit(AuthAuthenticated(user: currentState.user, token: newToken));
      }
    } catch (e) {}
  }
}
