class User {
  final int id;
  final String username;
  final String email;
  final String? phoneNumber;
  final bool emergencyMode;
  final bool isOwner;
  final bool isStaff;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.phoneNumber,
    this.emergencyMode = false,
    this.isOwner = false,
    this.isStaff = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user_id'] ?? json['id'],
      username: json['username'],
      email: json['email'],
      phoneNumber: json['phone_number'],
      emergencyMode: json['emergency_mode'] ?? false,
      isOwner: json['is_owner'] ?? false,
      isStaff: json['is_staff'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'emergency_mode': emergencyMode,
      'is_owner': isOwner,
      'is_staff': isStaff,
    };
  }
}
