import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class AuthRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    headers: {
      'Accept': 'application/json',
    },
  ));

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: '156911474525-eskikfb6mk5jmogpsrsf99ni52usjd6l.apps.googleusercontent.com',
  );

  Future<AuthResponse> getCurrentUser(String token) async {
    try {
      final response = await _dio.get(
        '/user',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Failed to fetch user'});
    }
  }

  Future<AuthResponse> login(String emailOrPhone, String password) async {
    try {
      final response = await _dio.post('/login', data: {
        'email': emailOrPhone,
        'password': password,
      });
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Connection error'});
    }
  }

  Future<AuthResponse> requestOtp(String identifier, String method) async {
    try {
      final response = await _dio.post('/request-otp', data: {
        'identifier': identifier,
        'method': method,
      });
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'OTP request failed'});
    }
  }

  Future<AuthResponse> verifyOtp(String identifier, String otpCode) async {
    try {
      final response = await _dio.post('/verify-otp', data: {
        'identifier': identifier,
        'otp_code': otpCode,
      });
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'OTP verification failed'});
    }
  }

  Future<AuthResponse> register(String name, String email, String password, String passwordConfirmation, String phoneNumber) async {
    try {
      final response = await _dio.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'phone_number': phoneNumber,
      });
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Registration failed'});
    }
  }

  Future<AuthResponse> forgotPassword(String email) async {
    try {
      final response = await _dio.post('/forgot-password', data: {'email': email});
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Failed to send reset link'});
    }
  }

  Future<AuthResponse> resetPassword(String email, String password, String passwordConfirmation, String token) async {
    try {
      final response = await _dio.post('/reset-password', data: {
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'token': token,
      });
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Reset password failed'});
    }
  }

  Future<AuthResponse> updateProfile({
    required String token,
    String? name,
    String? phoneNumber,
    dynamic avatar,
  }) async {
    try {
      Map<String, dynamic> data = {};
      if (name != null) data['name'] = name;
      if (phoneNumber != null) data['phone_number'] = phoneNumber;
      
      if (avatar != null) {
        if (kIsWeb) {
          data['avatar'] = MultipartFile.fromBytes(await avatar.readAsBytes(), filename: avatar.name);
        } else {
          data['avatar'] = await MultipartFile.fromFile(avatar.path, filename: avatar.name);
        }
      }

      FormData formData = FormData.fromMap(data);

      final response = await _dio.post(
        '/user/update-profile',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Update profile failed'});
    }
  }

  Future<AuthResponse> changePassword({
    required String token,
    required String oldPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final response = await _dio.post(
        '/change-password',
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Change password failed'});
    }
  }

  Future<bool> logout(String token) async {
    try {
      // 1. Logout dari Laravel
      await _dio.post(
        '/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      
      // 2. Logout dari Google (agar bisa pilih akun lain nanti)
      await _googleSignIn.signOut();
      
      return true;
    } catch (e) {
      // Tetap coba logout dari Google meskipun API gagal
      await _googleSignIn.signOut();
      return false;
    }
  }

  Future<void> updateFcmToken(String token, String fcmToken) async {
    try {
      await _dio.post(
        '/user/update-fcm-token',
        data: {'fcm_token': fcmToken},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      print('DEBUG Update FCM token error: $e');
    }
  }

  Future<AuthResponse> loginWithGoogle() async {
    try {
      // 1. Trigger Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return AuthResponse(success: false, message: 'Login Google dibatalkan');
      }

      // 2. Ambil Authentication (Token)
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        return AuthResponse(success: false, message: 'Gagal mendapatkan Token dari Google');
      }

      // 3. Kirim ke Laravel
      final response = await _dio.post('/login/google', data: {
        'id_token': idToken,
      });

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return AuthResponse.fromJson(e.response?.data ?? {'success': false, 'message': 'Koneksi ke server gagal'});
    } catch (e) {
      return AuthResponse(success: false, message: 'Terjadi kesalahan: $e');
    }
  }
}
