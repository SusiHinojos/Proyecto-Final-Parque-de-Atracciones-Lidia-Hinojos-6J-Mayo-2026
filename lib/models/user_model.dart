class UserModel {
  final String uid;
  final String name;
  final String lastName;
  final String email;
  final String phone;
  final String birthDate;
  final String photoUrl;
  final String role;

  UserModel({
    required this.uid,
    required this.name,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.birthDate,
    required this.photoUrl,
    required this.role,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      birthDate: map['birthDate'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      role: map['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'birthDate': birthDate,
      'photoUrl': photoUrl,
      'role': role,
    };
  }

  UserModel copyWith({
    String? name,
    String? lastName,
    String? email,
    String? phone,
    String? birthDate,
    String? photoUrl,
    String? role,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      birthDate: birthDate ?? this.birthDate,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
    );
  }
}