import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/due_utils.dart';
import 'common.dart';

/// [showTags] で「重要」「緊急」タグの表示を切り替え（Matrixページは false）
/// [onToggleComplete] で完了⇄未完了を切り替える
Widget buildTaskTile(
  BuildContext context, {
  required Quadrant q,
  required Task t,
  required VoidCallback onTapDetail,
  required VoidCallback onToggleComplete,
  bool showTags = true,
}) {
  final style = dueVisual(t.due);
  final hasNote = (t.note != null && t.note!.trim().isNotEmpty);
  final completed = t.completed;

  final titleStyle = TextStyle(
    fontWeight: style.bold ? FontWeight.w700 : FontWeight.w600,
    color: completed ? Colors.black54 : style.fgColor,
    decoration: completed ? TextDecoration.lineThrough : TextDecoration.none,
    decorationColor: Colors.black45,
    decorationThickness: 2,
  );

  final dueText = completed ? '完了済み' : dueLabel(t.due);
  final dueStyle = TextStyle(
    fontWeight: completed ? FontWeight.w400 : FontWeight.w600,
    color: completed ? Colors.black45 : style.fgColor,
    fontStyle: completed ? FontStyle.italic : FontStyle.normal,
  );

  final tileBg = completed ? Colors.green.withOpacity(0.08) : style.tileColor;

  return Container(
    color: tileBg,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: categoryAvatar(q, t.iconId, completed: completed),
      title: Text(t.title, style: titleStyle),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4), // タイトルとタグの間は常に4px予約
          if (showTags && !completed) ...[
            Wrap(
              spacing: 6,
              children: [
                if (q.isImportant) tagChip('重要', filled: true),
                if (q.isUrgent) tagChip('緊急', filled: true),
              ],
            ),
            const SizedBox(height: 4),
          ],
          Text(dueText, style: dueStyle),
          if (hasNote) ...[
            const SizedBox(height: 4),
            Text(
              t.note!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: completed ? Colors.black38 : style.subtleFgColor),
            ),
          ],
        ],
      ),
      // ▼ 右端のアイコン位置を固定（幅40px）し、完了/未完了どちらも IconButton で統一
      trailing: SizedBox(
        width: 40,
        child: IconButton(
          tooltip: completed ? '未完了に戻す' : '完了にする',
          icon: Icon(completed ? Icons.check_circle : Icons.check_circle_outline),
          color: completed ? Colors.green : null,
          onPressed: onToggleComplete,
        ),
      ),
      onTap: onTapDetail,
    ),
  );
}
