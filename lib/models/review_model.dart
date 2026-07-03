// ============================================================
// REVIEW MODEL
// ============================================================

class ReviewModel {
  final int? id;
  final int productId;
  final int userId;
  final String userName;
  final String? userPhoto;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    this.userPhoto,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'product_id': productId,
        'user_id': userId,
        'user_name': userName,
        'user_photo': userPhoto,
        'rating': rating,
        'comment': comment,
        'created_at': createdAt.toIso8601String(),
      };

  factory ReviewModel.fromMap(Map<String, dynamic> map) => ReviewModel(
        id: map['id'] as int?,
        productId: map['product_id'] as int,
        userId: map['user_id'] as int,
        userName: map['user_name'] as String,
        userPhoto: map['user_photo'] as String?,
        rating: (map['rating'] as num).toDouble(),
        comment: map['comment'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
