import 'package:flutter/material.dart';

void main() {
  runApp(const EisenhowerApp());
}

/// 象限（Quadrant）
enum Quadrant {
  importantUrgent,         // 重要で緊急（左上）
  importantNotUrgent,      // 重要だが緊急ではない（右上）
  notImportantUrgent,      // 重要ではないが緊急（左下）
  notImportantNotUrgent,   // 重要でも緊急でもない（右下）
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

/// タスクモデル
class Task {
  final int id;
  final String title;
  final String? note;
  final DateTime createdAt;
  final DateTime? due; // 期限（日付のみ）
  final int? iconId;   // カテゴリアイコン（_CategoryIconCatalog の index）

  const Task({
    required this.id,
    required this.title,
    this.note,
    required this.createdAt,
    this.due,
    this.iconId,
  });

  Task copyWith({
    int? id,
    String? title,
    String? note,
    DateTime? createdAt,
    DateTime? due,
    int? iconId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      due: due ?? this.due,
      iconId: iconId ?? this.iconId,
    );
  }
}

/// アイコンカタログ（数十種・日本語名）
class _CategoryIconCatalog {
  const _CategoryIconCatalog._();

  static const _items = <(String, IconData)>[
    ('タスク', Icons.task_alt),
    ('スター', Icons.star),
    ('バグ', Icons.bug_report),
    ('コード', Icons.code),
    ('ファイル', Icons.description),
    ('リスト', Icons.list_alt),
    ('フォーム', Icons.assignment),
    ('会議室', Icons.meeting_room),
    ('カレンダー', Icons.event),
    ('人', Icons.people),
    ('チャット', Icons.chat),
    ('メール', Icons.mail),
    ('電話', Icons.phone),
    ('お金', Icons.attach_money),
    ('貯蓄', Icons.savings),
    ('領収書', Icons.receipt_long),
    ('買い物', Icons.shopping_cart),
    ('家', Icons.home),
    ('仕事', Icons.work),
    ('健康', Icons.health_and_safety),
    ('薬', Icons.medication),
    ('フィットネス', Icons.fitness_center),
    ('ランニング', Icons.directions_run),
    ('自己啓発', Icons.self_improvement),
    ('勉強', Icons.school),
    ('本', Icons.menu_book),
    ('言語', Icons.language),
    ('ひらめき', Icons.lightbulb),
    ('工具', Icons.build),
    ('設定', Icons.settings),
    ('映画', Icons.movie),
    ('音楽', Icons.music_note),
    ('カメラ', Icons.camera_alt),
    ('写真', Icons.photo),
    ('ブラシ', Icons.brush),
    ('パレット', Icons.palette),
    ('植物', Icons.local_florist),
    ('料理', Icons.restaurant_menu),
    ('旅行', Icons.flight),
    ('電車', Icons.train),
    ('車', Icons.directions_car),
    ('地図', Icons.map),
    ('アラーム', Icons.alarm),
    ('サイエンス', Icons.science),
    ('ブックマーク', Icons.bookmark),
    ('クラウド', Icons.cloud),
    ('ダウンロード', Icons.download),
  ];

  static int get length => _items.length;
  static (String, IconData) byIndex(int i) => _items[i];
  static IconData iconByIndex(int? i) =>
      (i == null || i < 0 || i >= _items.length) ? Icons.task_alt : _items[i].$2;

  static int? indexOfName(String name) {
    final idx = _items.indexWhere((e) => e.$1 == name);
    return idx < 0 ? null : idx;
  }
}

class EisenhowerApp extends StatelessWidget {
  const EisenhowerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eisenhower Tasks',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        navigationBarTheme: const NavigationBarThemeData(
          height: 52,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
        visualDensity: const VisualDensity(horizontal: -1, vertical: -1),
      ),
      home: const HomeShell(),
    );
  }
}

/// ホームシェル（2タブ）
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  // データ：象限ごとのタスクリスト
  int _autoId = 0;
  final Map<Quadrant, List<Task>> _tasks = {
    Quadrant.importantUrgent: [],
    Quadrant.importantNotUrgent: [],
    Quadrant.notImportantUrgent: [],
    Quadrant.notImportantNotUrgent: [],
  };

  @override
  void initState() {
    super.initState();
    _seedDummyData();
  }

  void _seedDummyData() {
    DateTime d(int days) => DateTime.now().add(Duration(days: days)).onlyDate();

    void add(Quadrant q, String title, int inDays, [String? note, int? iconId]) {
      _tasks[q]!.add(Task(
        id: _autoId++,
        title: title,
        note: note,
        createdAt: DateTime.now(),
        due: d(inDays),
        iconId: iconId,
      ));
    }

    // 各区分5つずつ（合計20件）
    add(Quadrant.importantUrgent, '請求書の支払い', 1, '取引先Aへ振込',  _CategoryIconCatalog.indexOfName('お金'));
    add(Quadrant.importantUrgent, 'バグ修正 P1', 0, 'クラッシュ対応',     _CategoryIconCatalog.indexOfName('バグ'));
    add(Quadrant.importantUrgent, '面談準備', 2, null,                   _CategoryIconCatalog.indexOfName('人'));
    add(Quadrant.importantUrgent, '契約書レビュー', 3, null,              _CategoryIconCatalog.indexOfName('ファイル'));
    add(Quadrant.importantUrgent, '医者の予約', 1, null,                 _CategoryIconCatalog.indexOfName('健康'));

    add(Quadrant.importantNotUrgent, '資格勉強計画', 10, null,           _CategoryIconCatalog.indexOfName('勉強'));
    add(Quadrant.importantNotUrgent, '運動習慣づくり', 14, '週3回ランニング', _CategoryIconCatalog.indexOfName('フィットネス'));
    add(Quadrant.importantNotUrgent, '貯蓄の見直し', 9, null,            _CategoryIconCatalog.indexOfName('貯蓄'));
    add(Quadrant.importantNotUrgent, '読書：デザイン本', 12, null,       _CategoryIconCatalog.indexOfName('本'));
    add(Quadrant.importantNotUrgent, '英語学習プラン', 20, null,         _CategoryIconCatalog.indexOfName('言語'));

    add(Quadrant.notImportantUrgent, '社内アンケート回答', 2, null,      _CategoryIconCatalog.indexOfName('フォーム'));
    add(Quadrant.notImportantUrgent, '備品注文', 1, null,                _CategoryIconCatalog.indexOfName('買い物'));
    add(Quadrant.notImportantUrgent, '会議室予約', 3, null,              _CategoryIconCatalog.indexOfName('会議室'));
    add(Quadrant.notImportantUrgent, '経費精算の入力', 2, null,          _CategoryIconCatalog.indexOfName('領収書'));
    add(Quadrant.notImportantUrgent, '請求明細の確認', 4, null,          _CategoryIconCatalog.indexOfName('リスト'));

    add(Quadrant.notImportantNotUrgent, '映画を見る', 30, null,          _CategoryIconCatalog.indexOfName('映画'));
    add(Quadrant.notImportantNotUrgent, '部屋の模様替え', 25, null,      _CategoryIconCatalog.indexOfName('家'));
    add(Quadrant.notImportantNotUrgent, '写真の整理', 40, null,          _CategoryIconCatalog.indexOfName('写真'));
    add(Quadrant.notImportantNotUrgent, '観葉植物の植替え', 18, null,    _CategoryIconCatalog.indexOfName('植物'));
    add(Quadrant.notImportantNotUrgent, 'レシピの整理', 35, null,        _CategoryIconCatalog.indexOfName('料理'));
  }

  // CRUD + 移動
  void addTask(Quadrant q, String title, String? note, DateTime? due, int? iconId) {
    setState(() {
      _tasks[q]!.add(Task(
        id: _autoId++,
        title: title.trim(),
        note: (note?.trim().isEmpty ?? true) ? null : note!.trim(),
        createdAt: DateTime.now(),
        due: due?.onlyDate(),
        iconId: iconId,
      ));
    });
  }

  void editTask(Quadrant q, Task updated) {
    setState(() {
      final list = _tasks[q]!;
      final idx = list.indexWhere((t) => t.id == updated.id);
      if (idx != -1) list[idx] = updated;
    });
  }

  void deleteTask(Quadrant q, Task t) {
    setState(() {
      _tasks[q]!.removeWhere((x) => x.id == t.id);
    });
  }

  void moveTask(Quadrant from, Quadrant to, Task t) {
    if (from == to) return;
    setState(() {
      _tasks[from]!.removeWhere((x) => x.id == t.id);
      _tasks[to]!.add(t);
    });
  }

  List<(Quadrant, Task)> allTasksSorted() {
    final all = <(Quadrant, Task)>[];
    for (final q in Quadrant.values) {
      for (final t in _tasks[q]!) {
        all.add((q, t));
      }
    }
    all.sort((a, b) => _compareDue(a.$2.due, b.$2.due));
    return all;
  }

  static int _compareDue(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1; // 期限なしは後ろへ
    if (b == null) return -1;
    return a.onlyDate().compareTo(b.onlyDate());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          MatrixPage(
            tasks: _tasks,
            addTask: addTask,
            editTask: editTask,
            deleteTask: deleteTask,
            moveTask: moveTask,
          ),
          AllListPage(
            data: allTasksSorted(),
            onEdit: (q, t) => editTask(q, t),
            onDelete: (q, t) => deleteTask(q, t),
            onMove: (from, to, t) => moveTask(from, to, t),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_3x3), label: 'マトリクス'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: '一覧'),
        ],
      ),
    );
  }
}

/// 固定配置のカテゴリアイコン（ズレ防止）
Widget categoryAvatar(Quadrant q, int? iconId) {
  return SizedBox.square(
    dimension: 42,
    child: Center(
      child: CircleAvatar(
        radius: 18,
        backgroundColor: q.color.withOpacity(0.2),
        child: Icon(_CategoryIconCatalog.iconByIndex(iconId), color: q.color.darken()),
      ),
    ),
  );
}

/// 象限アイコン（2×2グリッドの該当象限のみ塗りつぶし）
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
        Expanded(
          child: Row(
            children: [
              Expanded(child: cell(tl)),
              const SizedBox(width: 1),
              Expanded(child: cell(tr)),
            ],
          ),
        ),
        const SizedBox(height: 1),
        Expanded(
          child: Row(
            children: [
              Expanded(child: cell(bl)),
              const SizedBox(width: 1),
              Expanded(child: cell(br)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// 2x2 のマトリクス表示ページ
class MatrixPage extends StatelessWidget {
  const MatrixPage({
    super.key,
    required this.tasks,
    required this.addTask,
    required this.editTask,
    required this.deleteTask,
    required this.moveTask,
  });

  final Map<Quadrant, List<Task>> tasks;
  final void Function(Quadrant, String, String?, DateTime?, int?) addTask;
  final void Function(Quadrant, Task) editTask;
  final void Function(Quadrant, Task) deleteTask;
  final void Function(Quadrant, Quadrant, Task) moveTask;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eisenhower タスク管理')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth > 700;
            if (twoColumns) {
              return Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _quadrantTile(context, Quadrant.importantUrgent)),
                        const SizedBox(width: 8),
                        Expanded(child: _quadrantTile(context, Quadrant.importantNotUrgent)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _quadrantTile(context, Quadrant.notImportantUrgent)),
                        const SizedBox(width: 8),
                        Expanded(child: _quadrantTile(context, Quadrant.notImportantNotUrgent)),
                      ],
                    ),
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  Expanded(child: _quadrantTile(context, Quadrant.importantUrgent)),
                  const SizedBox(height: 8),
                  Expanded(child: _quadrantTile(context, Quadrant.importantNotUrgent)),
                  const SizedBox(height: 8),
                  Expanded(child: _quadrantTile(context, Quadrant.notImportantUrgent)),
                  const SizedBox(height: 8),
                  Expanded(child: _quadrantTile(context, Quadrant.notImportantNotUrgent)),
                ],
              );
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('タスク追加'),
        onPressed: () => showTaskDialog(context),
      ),
    );
  }

  // タイル（1象限）
  Widget _quadrantTile(BuildContext context, Quadrant q) {
    final list = [...tasks[q]!];
    list.sort((a, b) => _HomeShellState._compareDue(a.due, b.due));

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: q.color.withOpacity(0.18),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                quadrantGlyph(q, size: 18),
                const SizedBox(width: 8),
                Text(q.label, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('タスクなし', style: TextStyle(color: Colors.black54)))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final task = list[index];
                      final style = dueVisual(task.due);
                      return Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          color: Colors.red.withOpacity(0.8),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        // 削除前に確認
                        confirmDismiss: (_) => showDeleteConfirmDialog(context, task.title),
                        onDismissed: (_) {
                          final home = context.findAncestorStateOfType<_HomeShellState>();
                          home?.deleteTask(q, task);
                          if (home != null) {
                            ScaffoldMessenger.of(home.context)
                                .showSnackBar(SnackBar(content: Text('削除しました: ${task.title}')));
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          color: style.tileColor,
                          child: ListTile(
                            leading: categoryAvatar(q, task.iconId), // ← 固定配置
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontWeight: style.bold ? FontWeight.w700 : FontWeight.w500,
                                color: style.fgColor,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dueLabel(task.due),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: style.fgColor,
                                  ),
                                ),
                                if (task.note != null)
                                  Text(
                                    task.note!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: style.subtleFgColor),
                                  ),
                              ],
                            ),
                            onTap: () => showTaskDetailDialog(context, q, task),
                            trailing: IconButton(
                              tooltip: '削除',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => confirmAndDelete(
                                context,
                                title: task.title,
                                doDelete: () {
                                  final home = context.findAncestorStateOfType<_HomeShellState>();
                                  home?.deleteTask(q, task);
                                },
                                scaffoldContext: context,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// 共通アラート
  Future<void> _alert(BuildContext context, String message) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('入力エラー'),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  /// 追加・編集ダイアログ（「重要」「緊急」の2チェックのみ／象限は自動判定）
  Future<void> showTaskDialog(
    BuildContext context, {
    (Quadrant, Task)? editing,
  }) async {
    final isEditing = editing != null;
    final currentQuadrantIfEditing = editing?.$1 ?? Quadrant.importantUrgent;
    final origTask = editing?.$2;

    // ダイアログを開く前に HomeShell を捕まえる（追加/編集で使う）
    final shell = context.findAncestorStateOfType<_HomeShellState>();
    final scaffoldCtx = shell?.context ?? context;

    final titleCtrl = TextEditingController(text: origTask?.title ?? '');
    final noteCtrl = TextEditingController(text: origTask?.note ?? '');
    DateTime? selectedDate = origTask?.due;
    int? selectedIconId = origTask?.iconId;

    // 重要/緊急の初期値：編集時は象限から復元、新規は分かりやすく両方ON
    bool important = isEditing ? currentQuadrantIfEditing.isImportant : true;
    bool urgent = isEditing ? currentQuadrantIfEditing.isUrgent : true;

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(builder: (ctx, setLocalState) {
          Future<void> pickDate() async {
            final now = DateTime.now();
            final first = now.onlyDate().subtract(const Duration(days: 365));
            final last = now.onlyDate().add(const Duration(days: 365 * 5));
            final res = await showDatePicker(
              context: ctx,
              initialDate: (selectedDate ?? now).onlyDate(),
              firstDate: first,
              lastDate: last,
              helpText: '期限を選択',
              confirmText: '決定',
              cancelText: 'キャンセル',
            );
            if (res != null) setLocalState(() => selectedDate = res.onlyDate());
          }

          Future<void> pickIcon() async {
            final result = await showModalBottomSheet<int?>(
              context: ctx,
              isScrollControlled: true,
              builder: (_) => _IconPickerSheet(initialId: selectedIconId),
            );
            if (result != null) setLocalState(() => selectedIconId = result);
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            titlePadding: const EdgeInsets.only(left: 24, right: 8, top: 16, bottom: 0),
            title: Row(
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
            content: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 重要/緊急のチェック（2つだけ）
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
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
                    ],
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '現在の区分: ${quadrantFromFlags(important, urgent).label}',
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'タイトル *',
                      border: OutlineInputBorder(),
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: noteCtrl,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'メモ（任意）',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: '期限（任意）',
                            border: OutlineInputBorder(),
                          ),
                          child: Text(selectedDate == null ? '未設定' : formatYMDW(selectedDate!)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: '期限を選択',
                        onPressed: pickDate,
                        icon: const Icon(Icons.event),
                      ),
                      IconButton.outlined(
                        tooltip: '期限をクリア',
                        onPressed: () => setLocalState(() => selectedDate = null),
                        icon: const Icon(Icons.clear),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // アイコン選択（必須）
                  Row(
                    children: [
                      categoryAvatar(quadrantFromFlags(important, urgent), selectedIconId),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'カテゴリアイコン *',
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            selectedIconId == null
                                ? '未選択（必須）'
                                : _CategoryIconCatalog.byIndex(selectedIconId!).$1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: pickIcon,
                        icon: const Icon(Icons.apps),
                        label: const Text('選択'),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'アイコンをクリア',
                        onPressed: () => setLocalState(() => selectedIconId = null),
                        icon: const Icon(Icons.delete_sweep),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text('キャンセル'),
                onPressed: () => Navigator.pop(dialogCtx),
              ),
              FilledButton(
                child: Text(isEditing ? '保存' : '追加'),
                onPressed: () async {
                  final title = titleCtrl.text.trim();

                  // 必須チェック
                  if (title.isEmpty) {
                    await _alert(dialogCtx, '「タイトル」は必須です。');
                    return;
                  }
                  if (selectedIconId == null) {
                    await _alert(dialogCtx, '「カテゴリアイコン」は必須です。');
                    return;
                  }
                  if (shell == null) {
                    Navigator.pop(dialogCtx);
                    return;
                  }

                  final qNew = quadrantFromFlags(important, urgent);

                  // 差し替える Task（同じ id を保持）
                  final base = origTask ??
                      Task(id: -1, title: title, note: noteCtrl.text, createdAt: DateTime.now());
                  final updated = base.copyWith(
                    title: title,
                    note: noteCtrl.text,
                    due: selectedDate?.onlyDate(), // ← 日付反映を明示
                    iconId: selectedIconId,
                  );

                  if (isEditing) {
                    if (qNew == currentQuadrantIfEditing) {
                      shell.editTask(currentQuadrantIfEditing, updated);
                    } else {
                      shell.moveTask(currentQuadrantIfEditing, qNew, updated);
                    }
                  } else {
                    shell.addTask(qNew, title, noteCtrl.text, selectedDate, selectedIconId);
                  }

                  Navigator.pop(dialogCtx);
                  ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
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

  /// タスク詳細ダイアログ（白背景・右上×・ボタンは編集/削除のみ）
  Future<void> showTaskDetailDialog(BuildContext context, Quadrant q, Task t) async {
    final shell = context.findAncestorStateOfType<_HomeShellState>();
    final scaffoldCtx = shell?.context ?? context;
    final style = dueVisual(t.due);

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          titlePadding: const EdgeInsets.only(left: 24, right: 8, top: 16, bottom: 0),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  t.title,
                  style: TextStyle(fontWeight: FontWeight.w700, color: style.fgColor),
                ),
              ),
              IconButton(
                tooltip: '閉じる',
                onPressed: () => Navigator.pop(dialogCtx),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          content: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    categoryAvatar(q, t.iconId), // ← 固定配置（詳細でも統一）
                    const SizedBox(width: 12),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (q.isImportant) _tagChip('重要', filled: true),
                        if (q.isUrgent) _tagChip('緊急', filled: true),
                      ],
                    ),
                  ],
                ),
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
                const SizedBox(height: 12),
                if (t.note != null) ...[
                  const Text('メモ', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(t.note!),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => confirmAndDelete(
                dialogCtx,
                title: t.title,
                doDelete: () => shell?.deleteTask(q, t),
                scaffoldContext: scaffoldCtx,
                closeDetailAfterDelete: true,
              ),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('削除'),
            ),
            FilledButton(
              onPressed: () {
                // 先に詳細を閉じてから編集ダイアログ
                Navigator.pop(dialogCtx);
                Future.microtask(() => showTaskDialog(context, editing: (q, t)));
              },
              child: const Text('編集'),
            ),
          ],
        );
      },
    );
  }
}

/// アイコン選択ボトムシート
class _IconPickerSheet extends StatelessWidget {
  const _IconPickerSheet({required this.initialId});
  final int? initialId;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('アイコンを選択', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context, null),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: _CategoryIconCatalog.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, i) {
                  final (name, iconData) = _CategoryIconCatalog.byIndex(i);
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
                            Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 全タスク一覧ページ（期限が近い順）
class AllListPage extends StatelessWidget {
  const AllListPage({
    super.key,
    required this.data,
    required this.onEdit,
    required this.onDelete,
    required this.onMove,
  });

  final List<(Quadrant, Task)> data;
  final void Function(Quadrant, Task) onEdit;
  final void Function(Quadrant, Task) onDelete;
  final void Function(Quadrant, Quadrant, Task) onMove;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('すべてのタスク')),
      body: data.isEmpty
          ? const Center(child: Text('タスクなし'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final (q, t) = data[index];
                final style = dueVisual(t.due);
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  color: style.tileColor,
                  child: ListTile(
                    leading: categoryAvatar(q, t.iconId), // ← 固定配置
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
                        Wrap(
                          spacing: 6,
                          children: [
                            if (q.isImportant) _tagChip('重要', filled: true),
                            if (q.isUrgent) _tagChip('緊急', filled: true),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dueLabel(t.due),
                          style: TextStyle(fontWeight: FontWeight.w600, color: style.fgColor),
                        ),
                        if (t.note != null)
                          Text(
                            t.note!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: style.subtleFgColor),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: '削除',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => confirmAndDelete(
                        context,
                        title: t.title,
                        doDelete: () => onDelete(q, t),
                        scaffoldContext: context,
                      ),
                    ),
                    onTap: () => MatrixPage(
                      tasks: const {},
                      addTask: (_, __, ___, ____, _____) {},
                      editTask: onEdit,
                      deleteTask: onDelete,
                      moveTask: onMove,
                    ).showTaskDetailDialog(context, q, t),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('タスク追加'),
        onPressed: () {
          MatrixPage(
            tasks: const {},
            addTask: (_, __, ___, ____, _____) {},
            editTask: onEdit,
            deleteTask: onDelete,
            moveTask: onMove,
          ).showTaskDialog(context);
        },
      ),
    );
  }

  static Chip _tagChip(String label, {bool filled = false}) {
    return Chip(
      side: BorderSide(color: Colors.grey.shade300),
      label: Text(label),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      color: filled ? const WidgetStatePropertyAll(Colors.black12) : null,
    );
  }
}

/// --- 期限の表示＆強調 --- ///
enum DueSeverity { none, normal, soon, tomorrow, today, overdue }

class DueStyle {
  final Color? tileColor;
  final Color fgColor;
  final Color subtleFgColor;
  final bool bold;
  final IconData? icon;
  const DueStyle({
    required this.tileColor,
    required this.fgColor,
    required this.subtleFgColor,
    required this.bold,
    this.icon,
  });
}

DueSeverity dueSeverity(DateTime? due) {
  if (due == null) return DueSeverity.none;
  final today = DateTime.now().onlyDate();
  final d = due.onlyDate();
  final diff = d.difference(today).inDays;
  if (diff < 0) return DueSeverity.overdue;
  if (diff == 0) return DueSeverity.today;
  if (diff == 1) return DueSeverity.tomorrow;
  if (diff <= 3) return DueSeverity.soon; // 3日以内は目立たせる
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
      return const DueStyle(
        tileColor: null,
        fgColor: Colors.black87,
        subtleFgColor: Colors.black54,
        bold: false,
      );
    case DueSeverity.none:
      return const DueStyle(
        tileColor: null,
        fgColor: Colors.black87,
        subtleFgColor: Colors.black54,
        bold: false,
      );
  }
}

/// 表示用：`YYYY/MM/DD 曜` 形式（曜日は日本語）
String formatYMDW(DateTime d) {
  const youbi = ['月', '火', '水', '木', '金', '土', '日'];
  final w = youbi[(d.weekday - 1) % 7];
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final da = d.day.toString().padLeft(2, '0');
  return '$y/$m/$da $w';
}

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

/// --- ユーティリティ --- ///
extension _DateOnly on DateTime {
  DateTime onlyDate() => DateTime(year, month, day);
}

extension _ColorX on Color {
  Color darken([double amount = .3]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
}

Chip _tagChip(String label, {bool filled = false}) {
  return Chip(
    side: BorderSide(color: Colors.grey.shade300),
    label: Text(label),
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    color: filled ? const WidgetStatePropertyAll(Colors.black12) : null,
  );
}

/// 重要/緊急のフラグ → 象限
Quadrant quadrantFromFlags(bool important, bool urgent) {
  if (important && urgent) return Quadrant.importantUrgent;
  if (important && !urgent) return Quadrant.importantNotUrgent;
  if (!important && urgent) return Quadrant.notImportantUrgent;
  return Quadrant.notImportantNotUrgent;
}

/// ------- 共通：削除確認＋実行（どの画面からも呼べる） -------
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

/// 汎用削除ハンドラ
Future<void> confirmAndDelete(
  BuildContext context, {
  required String title,
  required VoidCallback doDelete,
  BuildContext? scaffoldContext,
  bool closeDetailAfterDelete = false,
}) async {
  final confirmed = await showDeleteConfirmDialog(context, title);
  if (!confirmed) return;

  // 実際の削除
  doDelete();

  // 詳細ダイアログを閉じる必要があれば閉じる
  if (closeDetailAfterDelete) {
    Navigator.of(context).pop();
  }

  // スナックバーは Scaffold のあるコンテキストで
  final ctx = scaffoldContext ?? context;
  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('削除しました: $title')));
}
