import 'package:sana3ti/models/ouvrier.dart';
import 'package:sana3ti/models/photo.dart';

class Post {
  final int id;
  final Ouvrier ouvrier;
  final String? text;
  final List<Photo> photos;
  final DateTime createdAt;
  final int likesCount;
  final bool isLiked;

  Post({
    required this.id,
    required this.ouvrier,
    this.text,
    required this.photos,
    required this.createdAt,
    required this.likesCount,
    required this.isLiked,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      ouvrier: Ouvrier.fromJson(json['ouvrier']),
      text: json['text'],
      photos: (json['photos'] as List).map((photo) => Photo.fromJson(photo)).toList(),
      createdAt: DateTime.parse(json['created_at']),
      likesCount: json['likes_count'],
      isLiked: json['is_liked'],
    );
  }
}
