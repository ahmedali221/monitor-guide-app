class UserModel {
  final String id;
  final String email;
  final String name;
  final String? role;
  final int? tourCount;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.role,
    this.tourCount,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: json['role'],
      tourCount: json['tourCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'tourCount': tourCount,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    int? tourCount,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      tourCount: tourCount ?? this.tourCount,
    );
  }
}
