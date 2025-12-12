// [TIDAK PERLU LAGI] import 'dart:convert';

class User {
  final int id;
  final String name;
  final String email;
  final String? avatar;
  final String? bio;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.bio,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      // Memastikan tipe data yang sesuai dari JSON
      id: json['id'] as int, 
      name: json['name'] as String,
      email: json['email'] as String,
      // Menggunakan operator as 'String?' untuk properti yang bersifat nullable
      avatar: json['avatar'] as String?,
      bio: json['bio'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'bio': bio,
    };
  }
}