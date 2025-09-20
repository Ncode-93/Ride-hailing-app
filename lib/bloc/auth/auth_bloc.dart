import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthInitial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  void _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock validation - accept any non-empty email and password
    if (event.email.isNotEmpty && event.password.isNotEmpty) {
      // Create a mock user
      final user = User(
        id: '1',
        email: event.email,
        name: 'John Doe', // Mock name
      );
      
      emit(AuthSuccess(user: user));
    } else {
      emit(const AuthFailure(message: 'Email and password are required'));
    }
  }

  void _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) {
    emit(const AuthInitial());
  }
}
