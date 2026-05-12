class User {
  final String id;
  final String email;
  final String role;
  final String fullName;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.email,
    required this.role,
    required this.fullName,
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      email: json['email'] ?? '',
      role: json['role'] ?? 'manager',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      createdAt: json['created_at'] == null ? null : DateTime.tryParse(json['created_at']),
    );
  }
}
