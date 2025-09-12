extension DateOnly on DateTime {
  DateTime onlyDate() => DateTime(year, month, day);
}

/// 2025/09/05 金 のような表記
String formatYMDW(DateTime d) {
  const youbi = ['月', '火', '水', '木', '金', '土', '日'];
  final w = youbi[(d.weekday - 1) % 7];
  return '${d.year.toString().padLeft(4, '0')}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')} $w';
}
