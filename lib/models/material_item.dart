import '../core/media_url.dart';

class MaterialItem {
  final int id;
  final String title;
  final String slug;
  final String? imageUrl;
  final String content;
  final int order;

  MaterialItem({
    required this.id,
    required this.title,
    required this.slug,
    this.imageUrl,
    required this.content,
    required this.order,
  });

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    return MaterialItem(
      id: json['id'] as int,
      title: json['title'] as String,
      slug: json['slug'] as String,
      imageUrl: resolveMediaUrl(json['image_url'] as String?),
      content: json['content'] as String,
      order: json['order'] as int? ?? 0,
    );
  }
}
