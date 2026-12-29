class User {
  final int? id;
  final String username;
  final String passwordHash;
  final String createdAt;

  User({this.id, required this.username, required this.passwordHash, required this.createdAt});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password_hash': passwordHash,
      'created_at': createdAt,
    };
  }

  factory User.fromMap(Map<String, dynamic> m) {
    return User(
      id: m['id'] as int?,
      username: m['username'] as String,
      passwordHash: m['password_hash'] as String,
      createdAt: m['created_at'] as String,
    );
  }
}
