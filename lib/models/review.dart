import '../core/api/json.dart';

/// A product review. The shop has none yet, so parsing is permissive about
/// which name/date keys the server ends up using.
class Review {
  const Review({
    required this.id,
    required this.rating,
    this.author,
    this.title,
    this.comment,
    this.createdAt,
  });

  final int id;
  final double rating;
  final String? author;
  final String? title;
  final String? comment;
  final DateTime? createdAt;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: J.intOf(json['id']),
    rating: J.dbl(json['rating']),
    author: J.strOrNull(json['author']) ?? J.strOrNull(json['name']),
    title: J.strOrNull(json['title']),
    comment: J.strOrNull(json['comment']) ?? J.strOrNull(json['body']),
    createdAt: J.dateOf(json['created_at']),
  );

  static List<Review> listFrom(dynamic value) =>
      J.list(value).map(Review.fromJson).toList(growable: false);
}
