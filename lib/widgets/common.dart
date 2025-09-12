import 'package:flutter/material.dart';
import '../models/task.dart';
import '../catalog/category_icon_catalog.dart';
import '../utils/color_extensions.dart';

/// タグチップ（小さく・目立つ色）
Chip tagChip(String label, {bool filled = false}) {
  final isImportant = label == '重要';
  final isUrgent = label == '緊急';

  final Color filledBg =
      isUrgent ? Colors.redAccent : (isImportant ? Colors.indigoAccent : Colors.grey.shade700);
  final Color outlinedFg =
      isUrgent ? Colors.redAccent : (isImportant ? Colors.indigoAccent : Colors.black87);

  return Chip(
    label: Text(label),
    labelStyle: TextStyle(
      fontSize: 11,                    // ← 小さめ
      fontWeight: FontWeight.w800,     // ← 文字はクッキリ
      color: filled ? Colors.white : outlinedFg,
      height: 1.0,
    ),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: const VisualDensity(horizontal: -4, vertical: -4), // ← さらに小さく
    labelPadding: const EdgeInsets.symmetric(horizontal: 6),          // ← 余白を控えめに
    shape: const StadiumBorder(),
    backgroundColor: filled ? filledBg : Colors.transparent,          // ← 目立つ色
    side: filled ? BorderSide.none : BorderSide(color: outlinedFg.withOpacity(0.8), width: 1),
  );
}

/// 固定配置のカテゴリアイコン（行高さが変わってもズレない）
Widget categoryAvatar(Quadrant q, int? iconId) {
  return SizedBox.square(
    dimension: 42,
    child: Center(
      child: CircleAvatar(
        radius: 18,
        backgroundColor: q.color.withOpacity(0.2),
        child: Icon(CategoryIconCatalog.iconByIndex(iconId), color: q.color.darken()),
      ),
    ),
  );
}

/// 2×2 象限グリフ（該当セルのみ塗り）
Widget quadrantGlyph(Quadrant q, {double size = 18}) {
  final c = q.color;
  final tl = q == Quadrant.importantUrgent;
  final tr = q == Quadrant.importantNotUrgent;
  final bl = q == Quadrant.notImportantUrgent;
  final br = q == Quadrant.notImportantNotUrgent;

  Widget cell(bool filled) => Container(
        decoration: BoxDecoration(
          color: filled ? c : null,
          border: Border.all(color: Colors.black26, width: 0.7),
        ),
      );

  return SizedBox(
    width: size,
    height: size,
    child: Column(
      children: [
        Expanded(child: Row(children: [Expanded(child: cell(tl)), const SizedBox(width: 1), Expanded(child: cell(tr))])),
        const SizedBox(height: 1),
        Expanded(child: Row(children: [Expanded(child: cell(bl)), const SizedBox(width: 1), Expanded(child: cell(br))])),
      ],
    ),
  );
}

/// 汎用：削除確認
Future<bool> showDeleteConfirmDialog(BuildContext context, String title) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('削除の確認'),
      content: Text('「$title」を削除しますか？'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('キャンセル')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('削除'),
        ),
      ],
    ),
  );
  return ok == true;
}

/// 汎用：アラート（必須入力エラーなど）
Future<void> showInputAlert(BuildContext context, String message) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('入力エラー'),
      content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ),
  );
}
