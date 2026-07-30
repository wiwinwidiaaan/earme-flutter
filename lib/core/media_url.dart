import 'api_client.dart';

/// Turns whatever the API returns for an image/video field into a URL
/// Flutter can actually load.
///
/// Root cause of "gambar/video nggak kebaca": Laravel often returns a
/// relative storage path (e.g. "/storage/quiz/foo.jpg") instead of a
/// fully-qualified URL. CachedNetworkImage / VideoPlayerController need
/// a real http(s) URL, so a relative path just fails silently.
///
/// This is called once, at the model layer (fromJson), so every page
/// that uses image_url / video_url / thumbnail_url / icon_url gets a
/// working URL automatically — no per-page fix needed.
String? resolveMediaUrl(String? raw) {
  if (raw == null || raw.isEmpty) return null;

  // Already a full URL — leave it alone.
  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    return raw;
  }

  final base = ApiConfig.storageBaseUrl.endsWith('/')
      ? ApiConfig.storageBaseUrl
          .substring(0, ApiConfig.storageBaseUrl.length - 1)
      : ApiConfig.storageBaseUrl;
  final path = raw.startsWith('/') ? raw : '/$raw';

  return '$base$path';
}

/// Same idea, but for a required (non-nullable) field like videoUrl.
/// Falls back to an empty string only if the API truly sent nothing,
/// so callers that expect a String don't need null-handling.
String resolveMediaUrlRequired(String raw) => resolveMediaUrl(raw) ?? raw;
