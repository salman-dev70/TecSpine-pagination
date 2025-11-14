class UserModel {
  final int id;
  final String firstname;
  final String email;
  final String avatar;

  UserModel({
    required this.id,
    required this.firstname,
    required this.email,

    required this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      firstname: json['lastName'] ?? 'S',
      email: json['email'] ?? '',
      avatar: json['image'] ?? '',
    );
  }
}
