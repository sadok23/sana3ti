import 'package:sana3ti/models/user.dart';

class Admin {
  final String id;
  final User user;

  Admin({
    required this.id,
    required this.user,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'].toString(),
      user: User.fromJson(json['user']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
    };
  }
}
