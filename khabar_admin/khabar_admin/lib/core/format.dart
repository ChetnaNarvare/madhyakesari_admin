import 'i18n.dart';

const _monthsHi = [
  'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
  'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
];
const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "29 नवंबर 2026" / "29 Nov 2026".
String hindiDate(DateTime d) => '${d.day} ${(isEnglish ? _monthsEn : _monthsHi)[d.month - 1]} ${d.year}';

String hindiDateTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '${hindiDate(d)}, $h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
}

/// 12500 -> "12.5K"; large numbers in लाख/करोड़ (Hindi) or M (English).
String compactNumber(int n) {
  if (isEnglish) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }
  if (n >= 10000000) return '${(n / 10000000).toStringAsFixed(1)} करोड़';
  if (n >= 100000) return '${(n / 100000).toStringAsFixed(1)} लाख';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

/// "MP Paddy 2026!" -> "mp-paddy-2026". Hindi-only text gives "" (the backend then generates one).
String slugify(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'(^-+|-+$)'), '');

/// Bare 11-character YouTube ID, or the ID found in a YouTube link. null if neither.
String? youtubeIdFrom(String? value) {
  if (value == null) return null;
  final v = value.trim();
  if (RegExp(r'^[\w-]{11}$').hasMatch(v)) return v;
  return RegExp(r'(?:v=|youtu\.be/|embed/|shorts/|live/)([\w-]{11})').firstMatch(v)?.group(1);
}

String youtubeThumb(String id) => 'https://i.ytimg.com/vi/$id/hqdefault.jpg';
