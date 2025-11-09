import 'package:flutter/material.dart';

enum Role { client, ouvrier, admin }

class User {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String? photo;
  final String tel;
  final Role role;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.photo,
    required this.tel,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      photo: json['photo'],
      tel: json['tel'],
      role: Role.values.firstWhere((e) => e.toString().split('.').last == json['role']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'photo': photo,
      'tel': tel,
      'role': role.toString().split('.').last,
    };
  }
}
