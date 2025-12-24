class AuthResponse {
  final String token;
  final int userId;
  final String fullName;
  final String role;

  AuthResponse({
    required this.token,
    required this.userId,
    required this.fullName,
    required this.role,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      userId: json['userId'] as int,
      fullName: json['fullName'] as String? ?? '',
      role: json['role'] as String? ?? '',
    );
  }
}
