class User {
  final String id;
  final String username;
  final String email;
  final String? displayName;
  final String? bio;

  const User({
    required this.id,
    required this.username,
    required this.email,
    this.displayName,
    this.bio,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id']?.toString() ?? '',
        username: j['username'] ?? '',
        email: j['email'] ?? '',
        displayName: j['display_name'],
        bio: j['bio'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        if (displayName != null) 'display_name': displayName,
        if (bio != null) 'bio': bio,
      };

  String get displayLabel => displayName?.isNotEmpty == true ? displayName! : username;
  String get initials => username.isNotEmpty ? username[0].toUpperCase() : '?';
}
