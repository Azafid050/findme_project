import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? avatar;
  final String? avatarUrl;
  final String? phoneNumber;
  final String? googleId;
  final bool hasPassword;
  final int? reportsCount;
  final int? reportUpdatesCount;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.avatarUrl,
    this.phoneNumber,
    this.googleId,
    this.hasPassword = false,
    this.reportsCount,
    this.reportUpdatesCount,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      avatar: json['avatar'],
      avatarUrl: json['avatar_url'],
      phoneNumber: json['phone_number'],
      googleId: json['google_id'],
      hasPassword: json['has_password'] ?? false,
      reportsCount: json['reports_count'],
      reportUpdatesCount: json['report_updates_count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'avatar_url': avatarUrl,
      'phone_number': phoneNumber,
      'google_id': googleId,
      'has_password': hasPassword,
      'reports_count': reportsCount,
      'report_updates_count': reportUpdatesCount,
    };
  }

  @override
  List<Object?> get props => [id, name, email, avatar, avatarUrl, phoneNumber, googleId, hasPassword, reportsCount, reportUpdatesCount];
}

class AuthResponse {
  final bool success;
  final String message;
  final String? token;
  final User? user;

  AuthResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    var userData = json['user'] ?? json['data'];
    return AuthResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      token: json['token'],
      user: userData != null ? User.fromJson(userData) : null,
    );
  }
}
