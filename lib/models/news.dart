import 'user.dart';
import 'category.dart';
import 'comment.dart';

class News {
  final int id;
  final String title;
  final String excerpt;
  final String content;
  final String? image;
  final int views;
  final DateTime publishedAt;
  final User user;
  final Category category;
  final List<Comment>? comments;

  News({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.content,
    this.image,
    required this.views,
    required this.publishedAt,
    required this.user,
    required this.category,
    this.comments,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'],
      title: json['title'],
      excerpt: json['excerpt'],
      content: json['content'],
      image: json['image'],
      views: json['views'],
      publishedAt: DateTime.parse(json['published_at']),
      user: User.fromJson(json['user']),
      category: Category.fromJson(json['category']),
      comments: json['comments'] != null
          ? (json['comments'] as List)
              .map((c) => Comment.fromJson(c))
              .toList()
          : null,
    );
  }
}