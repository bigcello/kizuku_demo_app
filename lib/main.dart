import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models/task.dart';
import 'pages/matrix_page.dart';
import 'pages/all_list_page.dart';
import 'utils/datetime_extensions.dart';
import 'utils/due_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 縦向き固定（横向きにしない）
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    // 必要なら下向きも許可する場合は↓を有効化
    // DeviceOrientation.portraitDown,
  ]);
  runApp(const EisenhowerApp());
}

class EisenhowerApp extends StatelessWidget {
  const EisenhowerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eisenhower Tasks',
      // --- 日本語ローカライズ（カレンダー等が日本語表示に） ---
      locale: const Locale('ja'),
      supportedLocales: const [
        Locale('ja'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ---------------------------------------------------------
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        navigationBarTheme: const NavigationBarThemeData(
          height: 64,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
        visualDensity: const VisualDensity(horizontal: -1, vertical: -1),
      ),
      home: const HomeShell(),
    );
  }
}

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
    _seedDummyData(); // 各区分1件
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
    add(Quadrant.importantUrgent, '請求書の支払い', 1, '取引先Aへ振込', 0);
    add(Quadrant.importantNotUrgent, '資格勉強計画', 10, null, 12); // 勉強
    add(Quadrant.notImportantUrgent, '備品注文', 1, null, 9);      // 買い物
    add(Quadrant.notImportantNotUrgent, '映画を見る', 30, null, 21); // 映画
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

  void moveTask(Quadrant from, Quadrant to, Task updated) {
    if (from == to) {
      editTask(from, updated);
      return;
    }
    setState(() {
      _tasks[from]!.removeWhere((x) => x.id == updated.id);
      _tasks[to]!.add(updated);
    });
  }

  List<(Quadrant, Task)> allTasksSorted() {
    final all = <(Quadrant, Task)>[];
    for (final q in Quadrant.values) {
      for (final t in _tasks[q]!) {
        all.add((q, t));
      }
    }
    all.sort((a, b) => compareDue(a.$2.due, b.$2.due));
    return all;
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
            addTask: addTask,
            editTask: editTask,
            deleteTask: deleteTask,
            moveTask: moveTask,
          ),
        ],
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          visualDensity: const VisualDensity(horizontal: -1, vertical: 0),
        ),
        child: NavigationBar(
          height: 64,
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.grid_3x3), label: 'マトリクス'),
            NavigationDestination(icon: Icon(Icons.list_alt), label: '一覧'),
          ],
        ),
      ),
    );
  }
}
