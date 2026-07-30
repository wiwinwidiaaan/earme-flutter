import '../core/media_url.dart';

class DictionaryEntry {
  final int id;
  final int categoryId;
  final String term;
  final String slug;
  final String videoUrl;
  final String? thumbnailUrl;
  final String? description;
  final int order;

  DictionaryEntry({
    required this.id,
    required this.categoryId,
    required this.term,
    required this.slug,
    required this.videoUrl,
    this.thumbnailUrl,
    this.description,
    required this.order,
  });

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    return DictionaryEntry(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      term: json['term'] as String,
      slug: json['slug'] as String,
      videoUrl: resolveMediaUrlRequired(json['video_url'] as String),
      thumbnailUrl: resolveMediaUrl(json['thumbnail_url'] as String?),
      description: json['description'] as String?,
      order: json['order'] as int? ?? 0,
    );
  }
}
