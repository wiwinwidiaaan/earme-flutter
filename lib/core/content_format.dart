/// Small shared helpers for content-heavy pages (Artikel, Materi):
/// human-friendly Indonesian dates and a rough reading-time estimate.
/// Kept in one place so both features stay consistent and we don't
/// duplicate this logic per-page.
library content_format;

const _bulan = [
  '',
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Formats an ISO-ish date string ("2026-01-12" or "2026-01-12 10:30:00")
/// as "12 Jan 2026". Falls back to the raw input if it can't be parsed.
String formatShortDate(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  try {
    final datePart = raw.split(' ').first;
    final parsed = DateTime.parse(datePart);
    final month = _bulan[parsed.month];
    return '${parsed.day} $month ${parsed.year}';
  } catch (_) {
    return raw.split(' ').first;
  }
}

/// Rough reading time based on ~200 words/minute (Indonesian average),
/// rounded up and floored at 1 minute so nothing reads "0 menit baca".
String estimateReadingTime(String content) {
  final wordCount =
      content.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final minutes = (wordCount / 200).ceil();
  return '${minutes < 1 ? 1 : minutes} menit baca';
}
