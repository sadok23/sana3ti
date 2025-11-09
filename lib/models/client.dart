import 'package:sana3ti/models/user.dart';

enum ThemeChoice { dark, light }

class Client {
  final String id;
  final User user;
  final ThemeChoice theme;
  final String? position;
  final bool notification;
  final String? fcmToken;
  final double? rating; // Added rating field
  final int? reviewCount; // Added reviewCount field

  Client({
    required this.id,
    required this.user,
    required this.theme,
    this.position,
    required this.notification,
    this.fcmToken,
    this.rating, // Added to constructor
    this.reviewCount, // Added to constructor
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'].toString(),
      user: User.fromJson(json['user']),
      theme: ThemeChoice.values.firstWhere((e) => e.toString().split('.').last == json['theme']),
      position: json['position'],
      notification: json['notification'],
      fcmToken: json['fcm_token'],
      rating: json['rating']?.toDouble(), // Parse rating
      reviewCount: json['review_count'], // Parse reviewCount
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'theme': theme.toString().split('.').last,
      'position': position,
      'notification': notification,
      'fcm_token': fcmToken,
      'rating': rating, // Added to toJson
      'review_count': reviewCount, // Added to toJson
    };
  }
}
