import 'package:flutter/material.dart';

enum Quadrant {
  importantUrgent,
  importantNotUrgent,
  notImportantUrgent,
  notImportantNotUrgent,
}

extension QuadrantX on Quadrant {
  String get label {
    switch (this) {
      case Quadrant.importantUrgent:
        return '重要で緊急';
      case Quadrant.importantNotUrgent:
        return '重要だけど緊急じゃない';
      case Quadrant.notImportantUrgent:
        return '重要じゃないけど緊急';
      case Quadrant.notImportantNotUrgent:
        return '重要でも緊急でもない';
    }
  }

  bool get isImportant =>
      this == Quadrant.importantUrgent || this == Quadrant.importantNotUrgent;
  bool get isUrgent =>
      this == Quadrant.importantUrgent || this == Quadrant.notImportantUrgent;

  Color get color {
    switch (this) {
      case Quadrant.importantUrgent:
        return Colors.redAccent;
      case Quadrant.importantNotUrgent:
        return Colors.orangeAccent;
      case Quadrant.notImportantUrgent:
        return Colors.lightBlueAccent;
      case Quadrant.notImportantNotUrgent:
        return Colors.greenAccent;
    }
  }
}

/// 重要/緊急 フラグから象限を決定
Quadrant quadrantFromFlags(bool important, bool urgent) {
  if (important && urgent) return Quadrant.importantUrgent;
  if (important && !urgent) return Quadrant.importantNotUrgent;
  if (!important && urgent) return Quadrant.notImportantUrgent;
  return Quadrant.notImportantNotUrgent;
}

class Task {
  final int id;
  final String title;
  final String? note;
  final DateTime createdAt;
  final DateTime? due;
  final int? iconId;

  const Task({
    required this.id,
    required this.title,
    this.note,
    required this.createdAt,
    this.due,
    this.iconId,
  });

  // セントネルで「未指定」を表現し null 上書きを許容
  static const _unset = Object();

  Task copyWith({
    int? id,
    String? title,
    String? note,
    DateTime? createdAt,
    Object? due = _unset,
    Object? iconId = _unset,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      due: identical(due, _unset) ? this.due : due as DateTime?,
      iconId: identical(iconId, _unset) ? this.iconId : iconId as int?,
    );
  }
}

// CRUDコールバック型（ダイアログ/ページ間で共通）
typedef AddTaskCb    = void Function(Quadrant q, String title, String? note, DateTime? due, int? iconId);
typedef EditTaskCb   = void Function(Quadrant q, Task updated);
typedef DeleteTaskCb = void Function(Quadrant q, Task task);
typedef MoveTaskCb   = void Function(Quadrant from, Quadrant to, Task updated);
