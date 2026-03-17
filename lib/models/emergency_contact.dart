class EmergencyContact {
  final int? id;
  final String name;
  final String phoneNumber;
  final String? email;
  final String relationship;
  final bool isPrimary;
  final bool isTrustedCircle;
  final bool isActive;

  EmergencyContact({
    this.id,
    required this.name,
    required this.phoneNumber,
    this.email,
    required this.relationship,
    this.isPrimary = false,
    this.isTrustedCircle = false,
    this.isActive = true,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phone_number'],
      email: json['email'],
      relationship: json['relationship'],
      isPrimary: json['is_primary'] ?? false,
      isTrustedCircle: json['is_trusted_circle'] ?? false,
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'phone_number': phoneNumber,
      if (email != null) 'email': email,
      'relationship': relationship,
      'is_primary': isPrimary,
      'is_trusted_circle': isTrustedCircle,
      'is_active': isActive,
    };
  }
}
