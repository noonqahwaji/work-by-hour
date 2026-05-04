// lib/models/signup_data.dart
class SignUpData {
  final String fullName;
  final String name;
  final String email;
  final String phone;
  final String userType;
  final String password;
  final String passwordConfirmation;

  SignUpData({
    required this.fullName,
    required this.name,
    required this.email,
    required this.phone,
    required this.userType,
    required this.password,
    required this.passwordConfirmation,
  });

  // Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'name': name,
      'email': email,
      'phone': phone,
      'user_type': userType,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }

  // Copy with method for immutability
  SignUpData copyWith({
    String? fullName,
    String?name,
    String? email,
    String? phone,
    String? userType,
    String? password,
    String? passwordConfirmation,
  }) {
    return SignUpData(
      fullName: fullName ?? this.fullName,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      password: password ?? this.password,
      passwordConfirmation: passwordConfirmation ?? this.passwordConfirmation,
    );
  }
}
