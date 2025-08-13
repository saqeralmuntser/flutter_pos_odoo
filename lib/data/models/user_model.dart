class UserModel {
  final int id;
  final String name;
  final String username;
  final String? email;
  final String? image;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.email,
    this.image,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? json['display_name'] ?? '',
      username: json['login'] ?? '',
      email: json['email'],
      image: json['image_128'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'login': username,
        'email': email,
        'image_128': image,
      };
}
