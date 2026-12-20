import 'enums.dart';

class User {
  const User({
    required this.id,
    required this.username,
    required this.displayName,
    required this.role,
    this.isActive = true,
    this.createdAt,
  });

  final int id;
  final String username;
  final String displayName;
  final UserRole role;
  final bool isActive;
  final DateTime? createdAt;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      role: UserRole.fromApi(json['role'] as String),
      isActive: (json['isActive'] as bool?) ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'role': role.apiValue,
        'isActive': isActive,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };
}

class LoginResponse {
  const LoginResponse({
    required this.token,
    required this.expiresAt,
    required this.user,
  });

  final String token;
  final DateTime expiresAt;
  final User user;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class CreateUserRequest {
  const CreateUserRequest({
    required this.username,
    required this.displayName,
    required this.role,
    required this.password,
    this.pin,
  });

  final String username;
  final String displayName;
  final UserRole role;
  final String password;
  final String? pin;

  Map<String, dynamic> toJson() => {
        'username': username,
        'displayName': displayName,
        'role': role.apiValue,
        'password': password,
        'pin': pin,
      };
}
