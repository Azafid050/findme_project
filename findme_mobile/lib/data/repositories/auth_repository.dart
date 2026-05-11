import 'package:dio/dio.dart';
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

  Future<bool> logout(String token) async {
    try {
      await _dio.post(
        '/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return true;
    } catch (e) {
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
}
