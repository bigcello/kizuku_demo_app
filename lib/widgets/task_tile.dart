import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/due_utils.dart';
import 'common.dart';

/// メモが空なら余白も出さない。ゴミ箱アイコンなし（スワイプ削除対応）
/// [showTags] で「重要」「緊急」タグの表示を切り替え（Matrixページは false）
Widget buildTaskTile(
  BuildContext context, {
  required Quadrant q,
  required Task t,
  required VoidCallback onTapDetail,
  bool showTags = true,
}) {
  final style = dueVisual(t.due);
  final hasNote = (t.note != null && t.note!.trim().isNotEmpty);
  return Container(
    color: style.tileColor,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: categoryAvatar(q, t.iconId),
      title: Text(
        t.title,
        style: TextStyle(
          fontWeight: style.bold ? FontWeight.w700 : FontWeight.w600,
          color: style.fgColor,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // タイトルとタグの間の予約スペース（常に4px）
          const SizedBox(height: 4),

          if (showTags) ...[
            Wrap(
              spacing: 6,
              children: [
                if (q.isImportant) tagChip('重要', filled: true),
                if (q.isUrgent) tagChip('緊急', filled: true),
              ],
            ),
            // タグと期限ラベルの間のスペース（タグがある時だけ 4px）
            const SizedBox(height: 4),
          ],

          // 期限ラベル
          Text(
            dueLabel(t.due),
            style: TextStyle(fontWeight: FontWeight.w600, color: style.fgColor),
          ),

          // メモ（ある場合のみ）
          if (hasNote) ...[
            const SizedBox(height: 4),
            Text(
              t.note!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: style.subtleFgColor),
            ),
          ],
        ],
      ),
      onTap: onTapDetail,
    ),
  );
}
