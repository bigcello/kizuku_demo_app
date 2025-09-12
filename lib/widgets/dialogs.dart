import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/datetime_extensions.dart';
import '../utils/due_utils.dart';
import 'common.dart';
import '../catalog/category_icon_catalog.dart';

double _dialogTargetWidth(BuildContext ctx) {
  final w = MediaQuery.of(ctx).size.width;
  if (w >= 1200) return 840;
  if (w >= 900) return 780;
  if (w >= 650) return 720;
  return (w - 24).clamp(320, 720);
}

/// 小さめのアイコンボタン（TextField の suffixIcon 内に収まるサイズ）
class _TinyIconButton extends StatelessWidget {
  const _TinyIconButton({required this.icon, required this.tooltip, required this.onPressed});
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      padding: EdgeInsets.zero,
      visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
    );
  }
}

/// 日本語ロケールを強制した横長カレンダーダイアログ
Future<DateTime?> _showWideDatePicker(BuildContext context, DateTime? initial) async {
  DateTime temp = (initial ?? DateTime.now()).onlyDate();
  final targetW = _dialogTargetWidth(context);

  final dialog = AlertDialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
    titlePadding: const EdgeInsets.only(left: 24, right: 8, top: 16, bottom: 0),
    backgroundColor: Colors.white,
    title: SizedBox(
      width: targetW,
      child: Row(
        children: [
          const Expanded(child: Text('期限を選択', style: TextStyle(fontWeight: FontWeight.bold))),
          IconButton(onPressed: () => Navigator.pop(context, null), icon: const Icon(Icons.close)),
        ],
      ),
    ),
    content: SizedBox(
      width: targetW,
      child: CalendarDatePicker(
        initialDate: temp,
        firstDate: temp.subtract(const Duration(days: 365)),
        lastDate: temp.add(const Duration(days: 365 * 5)),
        onDateChanged: (d) => temp = d.onlyDate(),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('キャンセル')),
      FilledButton(onPressed: () => Navigator.pop(context, temp), child: const Text('決定')),
    ],
  );

  // 念のためここでも ja を明示（MaterialApp 側でも ja 指定済み）
  return showDialog<DateTime?>(
    context: context,
    builder: (ctx) => Localizations.override(locale: const Locale('ja'), context: ctx, child: dialog),
  );
}

/// 横長のアイコン選択ダイアログ
Future<int?> _showWideIconPicker(BuildContext context, {required int? initialId}) async {
  final targetW = _dialogTargetWidth(context);
  final count = CategoryIconCatalog.length;

  int crossAxisCount;
  if (targetW >= 800) {
    crossAxisCount = 8;
  } else if (targetW >= 720) {
    crossAxisCount = 7;
  } else if (targetW >= 600) {
    crossAxisCount = 6;
  } else {
    crossAxisCount = 5;
  }

  final dialog = AlertDialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
    titlePadding: const EdgeInsets.only(left: 24, right: 8, top: 16, bottom: 0),
    backgroundColor: Colors.white,
    title: SizedBox(
      width: targetW,
      child: Row(
        children: [
          const Expanded(child: Text('アイコンを選択', style: TextStyle(fontWeight: FontWeight.bold))),
          IconButton(onPressed: () => Navigator.pop(context, null), icon: const Icon(Icons.close)),
        ],
      ),
    ),
    content: SizedBox(
      width: targetW,
      child: GridView.builder(
        shrinkWrap: true,
        itemCount: count,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemBuilder: (context, i) {
          final (name, iconData) = CategoryIconCatalog.byIndex(i);
          final selected = i == initialId;
          return InkWell(
            onTap: () => Navigator.pop(context, i),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(iconData),
                    const SizedBox(height: 4),
                    Text(name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  return showDialog<int?>(
    context: context,
    builder: (ctx) => Localizations.override(locale: const Locale('ja'), context: ctx, child: dialog),
  );
}

/// 追加/編集ダイアログ
Future<void> openTaskDialog(
  BuildContext context, {
  (Quadrant, Task)? editing,
  required AddTaskCb addTask,
  required EditTaskCb editTask,
  required MoveTaskCb moveTask,
}) async {
  final isEditing = editing != null;
  final currentQuadrantIfEditing = editing?.$1 ?? Quadrant.importantUrgent;
  final origTask = editing?.$2;

  final titleCtrl = TextEditingController(text: origTask?.title ?? '');
  final noteCtrl = TextEditingController(text: origTask?.note ?? '');
  DateTime? selectedDate = origTask?.due;
  int? selectedIconId = origTask?.iconId;

  bool important = isEditing ? currentQuadrantIfEditing.isImportant : true;
  bool urgent = isEditing ? currentQuadrantIfEditing.isUrgent : true;

  await showDialog(
    context: context,
    builder: (dialogCtx) {
      return StatefulBuilder(builder: (ctx, setLocalState) {
        final targetW = _dialogTargetWidth(ctx);

        Future<void> pickDate() async {
          final res = await _showWideDatePicker(ctx, selectedDate);
          if (res != null) setLocalState(() => selectedDate = res.onlyDate());
        }

        Future<void> pickIcon() async {
          final result = await _showWideIconPicker(ctx, initialId: selectedIconId);
          if (result != null) setLocalState(() => selectedIconId = result);
        }

        final qPreview = quadrantFromFlags(important, urgent);
        final dateText = selectedDate == null ? '未設定' : formatYMDW(selectedDate!);
        final dateCtrl = TextEditingController(text: dateText);

        return AlertDialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          titlePadding: const EdgeInsets.only(left: 24, right: 8, top: 16, bottom: 0),
          title: SizedBox(
            width: targetW,
            child: Row(
              children: [
                Expanded(
                  child: Text(isEditing ? 'タスクを編集' : 'タスクを追加',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  tooltip: '閉じる',
                  onPressed: () => Navigator.pop(dialogCtx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          content: SizedBox(
            width: targetW,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // タグ（重要・緊急）
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    FilterChip(
                      selected: important,
                      label: const Text('重要'),
                      onSelected: (v) => setLocalState(() => important = v),
                    ),
                    FilterChip(
                      selected: urgent,
                      label: const Text('緊急'),
                      onSelected: (v) => setLocalState(() => urgent = v),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('現在の区分: ${qPreview.label}',
                        style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ),
                  const SizedBox(height: 12),

                  // 1) タイトル
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'タイトル *',
                      border: OutlineInputBorder(),
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 12),

                  // 2) カテゴリアイコン（領域タップで選択）
                  InkWell(
                    onTap: pickIcon,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'カテゴリアイコン *',
                        border: const OutlineInputBorder(),
                        // ▼ 位置統一：期限欄と同じく「選択」→「削除」の順で右端に固定
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _TinyIconButton(icon: Icons.apps, tooltip: 'アイコンを選択', onPressed: pickIcon),
                            if (selectedIconId != null)
                              _TinyIconButton(
                                icon: Icons.clear,
                                tooltip: 'アイコンをクリア',
                                onPressed: () => setLocalState(() => selectedIconId = null),
                              ),
                            const SizedBox(width: 4),
                          ],
                        ),
                        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: pickIcon,
                            child: categoryAvatar(qPreview, selectedIconId),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedIconId == null
                                  ? '未選択（必須）'
                                  : CategoryIconCatalog.byIndex(selectedIconId!).$1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // 右側は suffixIcon に統一したのでここには何も置かない
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3) 期限（入力欄の右側アイコンをアイコン欄と同じ構成に）
                  TextField(
                    controller: dateCtrl,
                    readOnly: true,
                    style: const TextStyle(overflow: TextOverflow.ellipsis),
                    decoration: InputDecoration(
                      labelText: '期限（任意）',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TinyIconButton(icon: Icons.event, tooltip: '期限を選択', onPressed: pickDate),
                          if (selectedDate != null)
                            _TinyIconButton(
                              icon: Icons.clear,
                              tooltip: '期限をクリア',
                              onPressed: () => setLocalState(() => selectedDate = null),
                            ),
                          const SizedBox(width: 4),
                        ],
                      ),
                      suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4) メモ
                  TextField(
                    controller: noteCtrl,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'メモ（任意）',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          actions: [
            TextButton(
              child: const Text('キャンセル'),
              onPressed: () => Navigator.pop(dialogCtx),
            ),
            FilledButton(
              child: Text(isEditing ? '保存' : '追加'),
              onPressed: () async {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) {
                  await showInputAlert(dialogCtx, '「タイトル」は必須です。');
                  return;
                }
                if (selectedIconId == null) {
                  await showInputAlert(dialogCtx, '「カテゴリアイコン」は必須です。');
                  return;
                }

                final qNew = quadrantFromFlags(important, urgent);
                final base = origTask ??
                    Task(id: -1, title: title, note: noteCtrl.text, createdAt: DateTime.now());
                final updated = base.copyWith(
                  title: title,
                  note: noteCtrl.text,
                  due: selectedDate?.onlyDate(), // nullでも反映
                  iconId: selectedIconId,
                );

                if (isEditing) {
                  if (qNew == currentQuadrantIfEditing) {
                    editTask(currentQuadrantIfEditing, updated);
                  } else {
                    moveTask(currentQuadrantIfEditing, qNew, updated);
                  }
                } else {
                  addTask(qNew, title, noteCtrl.text, selectedDate, selectedIconId);
                }

                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isEditing ? '保存しました: $title' : '追加しました: $title')),
                );
              },
            ),
          ],
        );
      });
    },
  );
}

/// 詳細ダイアログ（横長・日本語化はアプリ依存）
Future<void> showTaskDetailDialog(
  BuildContext context, {
  required Quadrant q,
  required Task t,
  required EditTaskCb editTask,
  required DeleteTaskCb deleteTask,
  required MoveTaskCb moveTask,
  required AddTaskCb addTask,
}) async {
  final style = dueVisual(t.due);
  final hasNote = (t.note != null && t.note!.trim().isNotEmpty);

  await showDialog(
    context: context,
    builder: (dialogCtx) {
      final targetW = _dialogTargetWidth(dialogCtx);
      return AlertDialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        titlePadding: const EdgeInsets.only(left: 24, right: 8, top: 16, bottom: 0),
        title: SizedBox(
          width: targetW,
          child: Row(
            children: [
              Expanded(
                child: Text(t.title,
                    style: TextStyle(fontWeight: FontWeight.w700, color: style.fgColor)),
              ),
              IconButton(tooltip: '閉じる', onPressed: () => Navigator.pop(dialogCtx), icon: const Icon(Icons.close)),
            ],
          ),
        ),
        content: SizedBox(
          width: targetW,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  categoryAvatar(q, t.iconId),
                  const SizedBox(width: 12),
                  Wrap(spacing: 6, children: [
                    if (q.isImportant) tagChip('重要', filled: true),
                    if (q.isUrgent) tagChip('緊急', filled: true),
                  ]),
                ]),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: style.tileColor ?? Colors.grey.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: (style.tileColor ?? Colors.transparent).withOpacity(0.6)),
                  ),
                  child: Row(
                    children: [
                      if (style.icon != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Icon(style.icon, color: style.fgColor),
                        ),
                      Expanded(
                        child: Text(
                          dueLabel(t.due),
                          style: TextStyle(fontWeight: FontWeight.w600, color: style.fgColor),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasNote) ...[
                  const SizedBox(height: 12),
                  const Text('メモ', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(t.note!),
                ],
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          TextButton(
            onPressed: () async {
              final ok = await showDeleteConfirmDialog(dialogCtx, t.title);
              if (!ok) return;
              deleteTask(q, t);
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('削除しました: ${t.title}')));
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              Future.microtask(() => openTaskDialog(
                    context,
                    editing: (q, t),
                    addTask: addTask,
                    editTask: editTask,
                    moveTask: moveTask,
                  ));
            },
            child: const Text('編集'),
          ),
        ],
      );
    },
  );
}
