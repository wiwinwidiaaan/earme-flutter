import '../core/media_url.dart';

class Article {
  final int id;
  final String title;
  final String slug;
  final String? imageUrl;
  final String content;
  final String? publishedAt;

  Article({
    required this.id,
    required this.title,
    required this.slug,
    this.imageUrl,
    required this.content,
    this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int,
      title: json['title'] as String,
      slug: json['slug'] as String,
      imageUrl: resolveMediaUrl(json['image_url'] as String?),
      content: json['content'] as String,
      publishedAt: json['published_at'] as String?,
    );
  }
}
