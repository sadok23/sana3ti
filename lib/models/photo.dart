class Photo {
  final int id;
  final String image;
  final DateTime uploadedAt;

  Photo({
    required this.id,
    required this.image,
    required this.uploadedAt,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'],
      image: json['image'],
      uploadedAt: DateTime.parse(json['uploaded_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }
}
