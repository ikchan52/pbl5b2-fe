class UserModel {
  final int? id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? googleId;
  final String? profilePicture;
  final String? token;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.googleId,
    this.profilePicture,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'],
      googleId: json['google_id'],
      profilePicture: json['profile_picture'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      'google_id': googleId,
      'profile_picture': profilePicture,
      'token': token,
    };
  }
}