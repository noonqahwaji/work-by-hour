// lib/models/api_response.dart
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? fromJsonT) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: fromJsonT != null && json['data'] != null ? fromJsonT(json['data']) : null,
      errors: json['errors'] != null ? Map<String, dynamic>.from(json['errors']) : null,
    );
  }
}

// lib/models/signup_response.dart
class SignUpResponse {
  final User user;
  final Profile? profile;
  final String token;
  final String tokenType;

  SignUpResponse({
    required this.user,
    required this.profile,
    required this.token,
    required this.tokenType,
  });

  factory SignUpResponse.fromJson(Map<String, dynamic> json) {
    return SignUpResponse(
      user: User.fromJson(json['user']),
      profile: json['profile'] != null ? Profile.fromJson(json['profile']) : null,
      token: json['token'],
      tokenType: json['token_type'] ?? 'Bearer',
    );
  }
}

// lib/models/user.dart
class User {
  final int id;
  final String name;
  final String fullName;
  final String email;
  final String phone;
  final String userType;
  final bool termsAccepted;

  User({
    required this.id,
    required this.name,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.userType,
    required this.termsAccepted,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      userType: json['user_type'] ?? '',
      termsAccepted: json['terms_accepted'] ?? false,
    );
  }

String get role => userType;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'user_type': userType,
      'terms_accepted': termsAccepted,
    };
  }
}

// lib/models/profile.dart
class Profile {
  final int id;
  final int userId;
  final String fullName;
  final String phone;
  final String userType;

  Profile({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.userType,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      fullName: json['full_name'] ?? '',
      phone: json['phone'] ?? '',
      userType: json['user_type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'phone': phone,
      'user_type': userType,
    };
  }
}