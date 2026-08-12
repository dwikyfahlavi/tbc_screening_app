class UserModel {
  final String name;
  final String email;
  final String alamat;
  final String? puskesmas;
  final String role;

  UserModel({
    required this.name,
    required this.email,
    required this.alamat,
    this.puskesmas,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] as String,
      email: json['email'] as String,
      alamat: json['alamat'] as String,
      puskesmas: json['puskesmas'] as String?,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'alamat': alamat,
      'puskesmas': puskesmas,
      'role': role,
    };
  }
}
