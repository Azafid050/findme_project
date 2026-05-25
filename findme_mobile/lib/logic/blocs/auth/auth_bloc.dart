import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/notification_service.dart';

// Events
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends AuthEvent {
  final String emailOrPhone;
  final String password;
  final bool rememberMe;
  LoginSubmitted(this.emailOrPhone, this.password, this.rememberMe);
}

class OtpRequested extends AuthEvent {
  final String identifier;
  final String method;
  OtpRequested(this.identifier, this.method);
}

class OtpSubmitted extends AuthEvent {
  final String identifier;
  final String otpCode;
  OtpSubmitted(this.identifier, this.otpCode);
}

class RegisterSubmitted extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String phoneNumber;
  RegisterSubmitted(this.name, this.email, this.password, this.passwordConfirmation, this.phoneNumber);
}

class ForgotPasswordSubmitted extends AuthEvent {
  final String email;
  ForgotPasswordSubmitted(this.email);
}

class ResetPasswordSubmitted extends AuthEvent {
  final String email;
  final String password;
  final String passwordConfirmation;
  final String token;
  ResetPasswordSubmitted(this.email, this.password, this.passwordConfirmation, this.token);
}

class UpdateProfileSubmitted extends AuthEvent {
  final String token;
  final String? name;
  final String? phoneNumber;
  final XFile? avatar;
  UpdateProfileSubmitted({required this.token, this.name, this.phoneNumber, this.avatar});
  @override
  List<Object?> get props => [token, name, phoneNumber, avatar];
}

class ChangePasswordSubmitted extends AuthEvent {
  final String token;
  final String oldPassword;
  final String newPassword;
  final String newPasswordConfirmation;
  ChangePasswordSubmitted({
    required this.token,
    required this.oldPassword,
    required this.newPassword,
    required this.newPasswordConfirmation,
  });
  @override
  List<Object?> get props => [token, oldPassword, newPassword, newPasswordConfirmation];
}

class LogoutRequested extends AuthEvent {}

class CheckAuthStatus extends AuthEvent {}
class LoginWithGoogleRequested extends AuthEvent {}

// States
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthUnauthenticated extends AuthState {}
class AuthAuthenticated extends AuthState {
  final User user;
  final String token;
  AuthAuthenticated(this.user, this.token);
  @override
  List<Object?> get props => [user, token];
}
class AuthOtpRequired extends AuthState {
  final User user;
  AuthOtpRequired(this.user);
  @override
  List<Object?> get props => [user];
}
class AuthOtpSent extends AuthState {
  final String identifier;
  final String method;
  AuthOtpSent(this.identifier, this.method);
}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
class AuthUpdateSuccess extends AuthAuthenticated {
  final String message;
  AuthUpdateSuccess(this.message, User user, String token) : super(user, token);
  @override
  List<Object?> get props => [message, user, token];
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<OtpRequested>(_onOtpRequested);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<ForgotPasswordSubmitted>(_onForgotPasswordSubmitted);
    on<ResetPasswordSubmitted>(_onResetPasswordSubmitted);
    on<UpdateProfileSubmitted>(_onUpdateProfileSubmitted);
    on<ChangePasswordSubmitted>(_onChangePasswordSubmitted);
    on<LoginWithGoogleRequested>(_onLoginWithGoogleRequested);
  }

  Future<void> _updateFcmToken(String token) async {
    try {
      final fcmToken = await NotificationService.getToken();
      if (fcmToken != null) {
        await authRepository.updateFcmToken(token, fcmToken);
      }
    } catch (e) {
      print('DEBUG FCM Update failed: $e');
    }
  }

  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    
    if (token != null) {
      final response = await authRepository.getCurrentUser(token);
      if ((response.success ?? false) && response.user != null) {
        emit(AuthAuthenticated(response.user!, token));
        // Update FCM Token in background
        _updateFcmToken(token);
      } else {
        await prefs.remove('auth_token');
        emit(AuthUnauthenticated());
      }
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onOtpSubmitted(OtpSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final response = await authRepository.verifyOtp(event.identifier, event.otpCode);
    if ((response.success ?? false) && response.token != null && response.user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', response.token!);
      // Fetch fresh user to get counts
      final freshUserResponse = await authRepository.getCurrentUser(response.token!);
      final userToUse = freshUserResponse.user ?? response.user!;
      emit(AuthAuthenticated(userToUse, response.token!));
      // Update FCM Token
      _updateFcmToken(response.token!);
    } else {
      emit(AuthError(response.message));
    }
  }

  Future<void> _onUpdateProfileSubmitted(UpdateProfileSubmitted event, Emitter<AuthState> emit) async {
    final prevState = state;
    emit(AuthLoading());
    
    final response = await authRepository.updateProfile(
      token: event.token,
      name: event.name,
      phoneNumber: event.phoneNumber,
      avatar: event.avatar,
    );
    
    if (response.success ?? false) {
      // Fetch fresh user data to get counts and all fields
      final freshUserResponse = await authRepository.getCurrentUser(event.token);
      if (freshUserResponse.success && freshUserResponse.user != null) {
        emit(AuthUpdateSuccess(response.message, freshUserResponse.user!, event.token));
      } else if (response.user != null) {
        emit(AuthUpdateSuccess(response.message, response.user!, event.token));
      }
    } else {
      emit(AuthError(response.message));
      if (prevState is AuthAuthenticated) {
        emit(AuthAuthenticated(prevState.user, prevState.token));
      }
    }
  }

  Future<void> _onChangePasswordSubmitted(ChangePasswordSubmitted event, Emitter<AuthState> emit) async {
    final prevState = state;
    emit(AuthLoading());
    final response = await authRepository.changePassword(
      token: event.token,
      oldPassword: event.oldPassword,
      newPassword: event.newPassword,
      newPasswordConfirmation: event.newPasswordConfirmation,
    );
    if (response.success) {
      if (prevState is AuthAuthenticated) {
        emit(AuthUpdateSuccess(response.message, prevState.user, prevState.token));
      }
    } else {
      emit(AuthError(response.message));
      if (prevState is AuthAuthenticated) {
        emit(AuthAuthenticated(prevState.user, prevState.token));
      }
    }
  }

  Future<void> _onResetPasswordSubmitted(ResetPasswordSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final response = await authRepository.resetPassword(
      event.email,
      event.password,
      event.passwordConfirmation,
      event.token,
    );
    if (response.success ?? false) {
      emit(AuthUnauthenticated());
    } else {
      emit(AuthError(response.message));
    }
  }

  Future<void> _onForgotPasswordSubmitted(ForgotPasswordSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final response = await authRepository.forgotPassword(event.email);
    if (response.success ?? false) {
      emit(AuthUnauthenticated());
    } else {
      emit(AuthError(response.message));
    }
  }

  Future<void> _onRegisterSubmitted(RegisterSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final response = await authRepository.register(
      event.name,
      event.email,
      event.password,
      event.passwordConfirmation,
      event.phoneNumber,
    );
    if (response.success ?? false) {
      final prefs = await SharedPreferences.getInstance();
      // Selalu simpan berdasarkan email hasil respon server agar konsisten
      if (response.user != null) {
        await prefs.setString('saved_password_${response.user!.email}', event.password);
        await prefs.setString('last_saved_password', event.password); // Global fallback
      }
      emit(AuthUnauthenticated());
    } else {
      emit(AuthError(response.message));
    }
  }

  Future<void> _onLoginSubmitted(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final prefs = await SharedPreferences.getInstance();
    if (event.rememberMe) {
      await prefs.setString('remembered_email', event.emailOrPhone);
    } else {
      await prefs.remove('remembered_email');
    }
    
    final response = await authRepository.login(event.emailOrPhone, event.password);
    if ((response.success ?? false) && response.user != null) {
      // Selalu simpan berdasarkan email hasil respon server agar konsisten
      await prefs.setString('saved_password_${response.user!.email}', event.password);
      await prefs.setString('last_saved_password', event.password); // Global fallback
      emit(AuthOtpRequired(response.user!));
    } else {
      emit(AuthError(response.message));
    }
  }

  Future<void> _onOtpRequested(OtpRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final response = await authRepository.requestOtp(event.identifier, event.method);
    if (response.success ?? false) {
      emit(AuthOtpSent(event.identifier, event.method));
    } else {
      emit(AuthError(response.message));
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      await authRepository.logout(currentState.token);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    // Kita TIDAK menghapus saved_password di sini agar tetap ada saat user masuk lagi (sesuai request)
    emit(AuthUnauthenticated());
  }

  Future<void> _onLoginWithGoogleRequested(LoginWithGoogleRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final response = await authRepository.loginWithGoogle();
    
    if ((response.success ?? false) && response.token != null && response.user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', response.token!);
      
      // Fetch fresh user to get counts
      final freshUserResponse = await authRepository.getCurrentUser(response.token!);
      final userToUse = freshUserResponse.user ?? response.user!;
      
      emit(AuthAuthenticated(userToUse, response.token!));
      
      // Update FCM Token
      _updateFcmToken(response.token!);
    } else {
      // Jika dibatalkan atau error, balik ke state unauthenticated
      if (response.message != 'Login Google dibatalkan') {
        emit(AuthError(response.message));
      }
      emit(AuthUnauthenticated());
    }
  }
}
