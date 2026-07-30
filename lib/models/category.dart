import '../core/media_url.dart';

class Category {
  final int id;
  final String name;
  final String slug;
  final String section; // 'direktori' | 'kategori'
  final String? iconUrl;
  final String? description;
  final int order;
  final int? entriesCount;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.section,
    this.iconUrl,
    this.description,
    required this.order,
    this.entriesCount,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      section: json['section'] as String,
      iconUrl: resolveMediaUrl(json['icon_url'] as String?),
      description: json['description'] as String?,
      order: json['order'] as int? ?? 0,
      entriesCount: json['entries_count'] as int?,
    );
  }
}
