import 'i18n.dart';

const _monthsHi = [
  'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून',
  'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'
];
const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
const _daysHi = ['सोमवार', 'मंगलवार', 'बुधवार', 'गुरुवार', 'शुक्रवार', 'शनिवार', 'रविवार'];
const _daysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// "29 नवंबर 2026" / "29 November 2026"; with weekday: "रविवार, 29 नवंबर 2026".
String hindiDate(DateTime d, {bool weekday = false}) {
  final months = isEnglish ? _monthsEn : _monthsHi;
  final days = isEnglish ? _daysEn : _daysHi;
  final day = weekday ? '${days[d.weekday - 1]}, ' : '';
  return '$day${d.day} ${months[d.month - 1]} ${d.year}';
}

/// "5 मिनट पहले" / "5 minutes ago".
String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return tr('अभी', 'just now');
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    return tr('$m मिनट पहले', m == 1 ? '1 minute ago' : '$m minutes ago');
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    return tr('$h घंटे पहले', h == 1 ? '1 hour ago' : '$h hours ago');
  }
  final days = diff.inDays;
  return tr('$days दिन पहले', days == 1 ? '1 day ago' : '$days days ago');
}
