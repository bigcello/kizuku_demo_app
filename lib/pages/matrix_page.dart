import 'package:flutter/material.dart';
import '../models/task.dart';
import '../utils/due_utils.dart';
import '../widgets/common.dart';
import '../widgets/task_tile.dart';
import '../widgets/dialogs.dart';

class MatrixPage extends StatefulWidget {
  const MatrixPage({
    super.key,
    required this.tasks,
    required this.addTask,
    required this.editTask,
    required this.deleteTask,
    required this.moveTask,
    required this.completeTask,
  });

  final Map<Quadrant, List<Task>> tasks;
  final AddTaskCb addTask;
  final EditTaskCb editTask;
  final DeleteTaskCb deleteTask;
  final MoveTaskCb moveTask;
  final CompleteTaskCb completeTask;

  @override
  State<MatrixPage> createState() => _MatrixPageState();
}

class _MatrixPageState extends State<MatrixPage> {
  Quadrant _open = Quadrant.importantUrgent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('タスク管理')), // ← 変更
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth > 700;

            List<Widget> quadrantColumn(List<Quadrant> qs) =>
                qs.map((q) => _quadrantSection(context, q)).toList();

            if (twoColumns) {
              return Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Column(children: quadrantColumn([Quadrant.importantUrgent, Quadrant.notImportantUrgent]))),
                        const SizedBox(width: 8),
                        Expanded(child: Column(children: quadrantColumn([Quadrant.importantNotUrgent, Quadrant.notImportantNotUrgent]))),
                      ],
                    ),
                  ),
                ],
              );
            } else {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    _quadrantSection(context, Quadrant.importantUrgent),
                    _quadrantSection(context, Quadrant.importantNotUrgent),
                    _quadrantSection(context, Quadrant.notImportantUrgent),
                    _quadrantSection(context, Quadrant.notImportantNotUrgent),
                  ],
                ),
              );
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('タスク追加'),
        onPressed: () => openTaskDialog(
          context,
          addTask: widget.addTask,
          editTask: widget.editTask,
          moveTask: widget.moveTask,
        ),
      ),
    );
  }

  int _compareForList(Task a, Task b) {
    if (a.completed != b.completed) {
      return a.completed ? 1 : -1;
    }
    return compareDue(a.due, b.due);
  }

  Widget _quadrantSection(BuildContext context, Quadrant q) {
    final list = [...widget.tasks[q]!];
    list.sort(_compareForList);

    final isOpen = _open == q;
    final count = list.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = q),
            child: Container(
              width: double.infinity,
              color: q.color.withOpacity(0.18),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  quadrantGlyph(q, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('${q.label}（$count）', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 180),
                    turns: isOpen ? 0.5 : 0,
                    child: const Icon(Icons.keyboard_arrow_down),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 180),
            crossFadeState: isOpen ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            firstChild: _buildTaskList(context, q, list),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, Quadrant q, List<Task> list) {
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text('タスクなし', style: TextStyle(color: Colors.black54))),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade300),
      itemBuilder: (context, index) {
        final t = list[index];
        return Dismissible(
          key: ValueKey('q${q.index}_${t.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 36),
            color: Colors.red.withOpacity(0.85),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) => showDeleteConfirmDialog(context, t.title),
          onDismissed: (_) => widget.deleteTask(q, t),
          child: buildTaskTile(
            context,
            q: q,
            t: t,
            onTapDetail: () => showTaskDetailDialog(
              context,
              q: q,
              t: t,
              editTask: widget.editTask,
              deleteTask: widget.deleteTask,
              moveTask: widget.moveTask,
              addTask: widget.addTask,
            ),
            onToggleComplete: () async {
              final toCompleted = !t.completed;
              final ok = await showToggleCompleteConfirmDialog(
                context,
                title: t.title,
                toCompleted: toCompleted,
              );
              if (!ok) return;
              widget.completeTask(q, t);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(toCompleted ? '完了にしました: ${t.title}' : '未完了に戻しました: ${t.title}')),
              );
            },
            showTags: false,
          ),
        );
      },
    );
  }
}
