part of 'auth_cubit.dart';

abstract class AppAuthState {}

class AuthInitial extends AppAuthState {}

class AuthLoading extends AppAuthState {}

class AuthSuccess extends AppAuthState {}

class AuthPasswordSent extends AppAuthState {}

class AuthLoggedOut extends AppAuthState {}

class AuthLoggedInUser extends AppAuthState {}

class AuthLoggedInDriver extends AppAuthState {}

class AuthLoggedInAdmin extends AppAuthState {}

class AuthOtpSent extends AppAuthState {}

class AuthOtpVerified extends AppAuthState {}

class AuthOtpLoading extends AppAuthState {}

class AuthPasswordRecovery extends AppAuthState {}

class AuthGoogleLoading extends AppAuthState {}

class AuthGoogleSuccess extends AppAuthState {}

class AuthError extends AppAuthState {
  final String message;
  final ErrorType type;

  AuthError({required this.message, required this.type});
}
