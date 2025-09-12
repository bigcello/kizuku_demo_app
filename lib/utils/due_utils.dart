import 'package:flutter/material.dart';
import 'datetime_extensions.dart';

enum DueSeverity { none, normal, soon, tomorrow, today, overdue }

class DueStyle {
  final Color? tileColor;
  final Color fgColor;
  final Color subtleFgColor;
  final bool bold;
  final IconData? icon;
  const DueStyle({required this.tileColor, required this.fgColor, required this.subtleFgColor, required this.bold, this.icon});
}

DueSeverity dueSeverity(DateTime? due) {
  if (due == null) return DueSeverity.none;
  final today = DateTime.now().onlyDate();
  final d = due.onlyDate();
  final diff = d.difference(today).inDays;
  if (diff < 0) return DueSeverity.overdue;
  if (diff == 0) return DueSeverity.today;
  if (diff == 1) return DueSeverity.tomorrow;
  if (diff <= 3) return DueSeverity.soon;
  return DueSeverity.normal;
}

DueStyle dueVisual(DateTime? due) {
  final s = dueSeverity(due);
  switch (s) {
    case DueSeverity.overdue:
      return DueStyle(
        tileColor: Colors.red.withOpacity(0.15),
        fgColor: Colors.red.shade700,
        subtleFgColor: Colors.red.shade600,
        bold: true,
        icon: Icons.warning_amber_rounded,
      );
    case DueSeverity.today:
      return DueStyle(
        tileColor: Colors.orange.withOpacity(0.16),
        fgColor: Colors.deepOrange.shade700,
        subtleFgColor: Colors.deepOrange.shade600,
        bold: true,
        icon: Icons.priority_high,
      );
    case DueSeverity.tomorrow:
      return DueStyle(
        tileColor: Colors.amber.withOpacity(0.14),
        fgColor: Colors.amber.shade900,
        subtleFgColor: Colors.amber.shade800,
        bold: true,
        icon: Icons.access_time_filled,
      );
    case DueSeverity.soon:
      return DueStyle(
        tileColor: Colors.yellow.withOpacity(0.12),
        fgColor: Colors.brown.shade700,
        subtleFgColor: Colors.brown.shade600,
        bold: false,
        icon: Icons.schedule,
      );
    case DueSeverity.normal:
    case DueSeverity.none:
      return const DueStyle(tileColor: null, fgColor: Colors.black87, subtleFgColor: Colors.black54, bold: false);
  }
}

/// null=後ろ、日付ソート昇順
int compareDue(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return a.onlyDate().compareTo(b.onlyDate());
}

/// 期限ラベル（今日/明日/あとX日/経過）
String dueLabel(DateTime? due) {
  if (due == null) return '期限: なし';
  final today = DateTime.now().onlyDate();
  final d = due.onlyDate();
  final diff = d.difference(today).inDays;
  final base = formatYMDW(d);
  if (diff == 0) return '期限: $base（今日）';
  if (diff == 1) return '期限: $base（明日）';
  if (diff < 0) return '期限: $base（${-diff}日前に経過）';
  return '期限: $base（あと$diff日）';
}
