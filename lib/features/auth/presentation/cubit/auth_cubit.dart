import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../../../core/errors/exceptions.dart';
import '../../../../main.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_up.dart';
import '../../domain/usecases/reset_password.dart';
import '../../domain/usecases/sign_out.dart';
part 'auth_state.dart';

@singleton
class AuthCubit extends Cubit<AppAuthState> {
  final SignInUseCase signIn;
  final SignInWithGoogleUseCase signInWithGoogle;
  final SignUpUseCase signUp;
  final SendResetPasswordUseCase sendResetPassword;
  final UpdatePasswordUseCase updatePassword;
  final SignOutUseCase signOut;

  AuthCubit({
    required this.signIn,
    required this.signInWithGoogle,
    required this.signUp,
    required this.sendResetPassword,
    required this.updatePassword,
    required this.signOut,
  }) : super(AuthInitial());

  final _client = supabase.Supabase.instance.client;
  StreamSubscription? _authSub;
  int _sessionLock = 0;

  /// ================= PROFILE =================
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final res = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return res;
    } catch (e) {
      return null;
    }
  }

  /// ================= ROLE =================
  Future<String> _getRole(String userId) async {
    final data = await _client
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .maybeSingle();

    return data?['role'] as String? ?? 'user';
  }

  /// ================= HANDLE SESSION =================
  String? _lastEventKey;
  Future<void> _handleSession() async {
    final int currentLock = ++_sessionLock;
    final user = _client.auth.currentUser;

    print("\n🧠 HANDLE SESSION START");
    print("👤 USER ID: ${user?.id}");

    if (user == null) {
      print("❌ USER NULL → LOGGED OUT");
      emit(AuthLoggedOut());
      return;
    }
    print("\n🧠 HANDLE SESSION START");
    print("🔐 LOCK: $currentLock");

    final role = await _getRole(user.id);

    print(
      "🎭 ROLE FROM DB: $role",
    ); // 🔥 check if another call happened أثناء await
    if (currentLock != _sessionLock) {
      print("⛔ STALE SESSION CALL → IGNORE");
      return;
    }
    final eventKey = "${user.id}_$role";
    print("eventKey: $eventKey");

    if (role == 'admin') {
      print("👑 EMIT ADMIN");
      emit(AuthLoggedInAdmin());
    } else if (role == 'driver') {
      print("🚗 EMIT DRIVER");
      emit(AuthLoggedInDriver());
    } else {
      print("👤 EMIT USER");
      emit(AuthLoggedInUser());
    }

    print("🟢 HANDLE SESSION DONE\n");
  }

  /// ================= LISTENER =================
  void listenToAuthChanges() {
    _authSub?.cancel();

    print("👂 AUTH LISTENER STARTED");

    _authSub = _client.auth.onAuthStateChange.listen((data) async {
      print("\n==============================");
      print("⚡ AUTH EVENT: ${data.event}");
      print("📦 SESSION: ${data.session}");
      print("👤 USER: ${data.session?.user}");
      print("==============================\n");

      switch (data.event) {
        case supabase.AuthChangeEvent.initialSession:
          print("🚀 INITIAL SESSION RECEIVED");

          if (data.session == null) {
            print("❌ NO SESSION → EMIT LOGGED OUT");
            emit(AuthLoggedOut());
          } else {
            print("✅ SESSION EXISTS → HANDLE SESSION");
            await _handleSession();
          }
          break;
        case supabase.AuthChangeEvent.passwordRecovery:
          print("🔑 User in password recovery mode");

          if (data.session != null) {
            navigatorKey.currentState?.pushNamed('/reset-password');
          }
          break;
        case supabase.AuthChangeEvent.signedIn:
          print("🎉 SIGNED IN EVENT");

          if (data.session != null) {
            await _handleSession();
          } else {
            print("⚠️ SIGNED IN BUT SESSION NULL");
            emit(AuthLoggedOut());
          }
          break;

        case supabase.AuthChangeEvent.signedOut:
          print("❌ SIGNED OUT EVENT");
          emit(AuthLoggedOut());
          break;

        case supabase.AuthChangeEvent.tokenRefreshed:
          print("🔄 TOKEN REFRESHED");
          break;

        case supabase.AuthChangeEvent.userUpdated:
          print("👤 USER UPDATED");
          break;

        default:
          print("⏳ UNKNOWN EVENT: ${data.event}");
      }
    });
  }

  /// ================= LOGIN =================
  Future<void> login(String email, String password) async {
    emit(AuthLoading());

    try {
      await signIn(email, password);
    } catch (e) {
      emit(_mapError(e));
    }
  }

  /// ================= GOOGLE =================
  Future<void> loginWithGoogle() async {
    print("🚀 GOOGLE LOGIN: STARTED");
    emit(AuthGoogleLoading());

    try {
      print("🔐 CALLING SUPABASE GOOGLE SIGN-IN...");

      await signInWithGoogle();

      print("📞 SUPABASE GOOGLE SIGN-IN RETURNED");
      print("👤 CURRENT USER AFTER LOGIN: ${_client.auth.currentUser}");
      print("📦 CURRENT SESSION: ${_client.auth.currentSession}");
    } catch (e) {
      print("❌ GOOGLE LOGIN ERROR: $e");
      emit(_mapError(e));
    }
  }

  /// ================= REGISTER =================
  Future<void> register(String email, String password) async {
    emit(AuthLoading());

    try {
      await signUp(email.trim().toLowerCase(), password);

      emit(AuthSuccess());
    } catch (e) {
      emit(_mapError(e));
    }
  }

  /// ================= RESET PASSWORD =================
  Future<void> sendResetPass(String email) async {
    emit(AuthLoading());

    try {
      await sendResetPassword(email);
      emit(AuthPasswordSent());
    } catch (e) {
      emit(_mapError(e));
    }
  }

  /// ================= UPDATE PASSWORD =================
  Future<void> updatePass(String password) async {
    emit(AuthLoading());

    try {
      await updatePassword(password);
      await signOut();
      emit(AuthSuccess());
    } catch (e) {
      emit(_mapError(e));
    }
  }

  /// ================= LOGOUT =================
  Future<void> logout() async {
    emit(AuthLoading());

    try {
      await signOut();
      emit(AuthLoggedOut());
    } catch (e) {
      emit(_mapError(e));
    }
  }

  /// ================= ERROR =================
  AuthError _mapError(dynamic e) {
    if (e is AppException) {
      return AuthError(message: e.message, type: e.type);
    }

    return AuthError(message: e.toString(), type: ErrorType.auth);
  }

  /// ================= Close =================
  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
