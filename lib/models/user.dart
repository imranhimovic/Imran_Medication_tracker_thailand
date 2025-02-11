class User {
  final String name;
  final String password; // Ideally, passwords shouldn't be stored in the frontend
  final String createdAt;

  User({
    required this.name,
    required this.password,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'] ?? 'Unknown', // Default to 'Unknown' if null
      password: json['password'] ?? '', // Default to empty string if null
      createdAt: json['created_at'] ?? 'N/A', // Default to 'N/A' if null
    );
  }
}
