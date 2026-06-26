class AdminModel {
  final int? id;
  final String name;
  final String? username;
  final String email;
  final String? profilePicture;
  final String? token;

  AdminModel({
    this.id,
    required this.name,
    this.username,
    required this.email,
    this.profilePicture,
    this.token,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['id'],
      name: json['name'] ?? '',
      username: json['username'],
      email: json['email'] ?? '',
      profilePicture: json['profile_picture'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'profile_picture': profilePicture,
      'token': token,
    };
  }
}