import 'json_fields.dart';

enum UserRole { customer, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.address,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String address;

  factory AppUser.fromJson(Json json) => AppUser(
    id: jsonId(json['id']),
    name: json['name'] as String,
    email: json['email'] as String,
    role: switch (json['role']) {
      'customer' => UserRole.customer,
      'admin' => UserRole.admin,
      _ => throw const FormatException('Unknown user role'),
    },
    address: (json['address'] as String?) ?? '',
  );
}

class AuthResponse {
  const AuthResponse({required this.token, required this.user});

  final String token;
  final AppUser user;

  factory AuthResponse.fromJson(Json json) {
    final token = json['token'] as String;
    if (token.trim().isEmpty) {
      throw const FormatException('Missing session token');
    }
    return AuthResponse(
      token: token,
      user: AppUser.fromJson(json['user'] as Json),
    );
  }
}
