class UserModel {
  final String id;
  final String name;
  final String nim;
  final bool isAdmin;

  UserModel({
    required this.id,
    required this.name,
    required this.nim,
    this.isAdmin = false,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      nim: map['nim'] ?? '',
      isAdmin: map['isAdmin'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'nim': nim,
      'isAdmin': isAdmin,
    };
  }
}
