import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/dialogs.dart';
import '../widgets/common.dart';
import '../utils/due_utils.dart';

class AllListPage extends StatelessWidget {
  const AllListPage({
    super.key,
    required this.data,
    required this.addTask,
    required this.editTask,
    required this.deleteTask,
    required this.moveTask,
    required this.completeTask,
  });

  final List<(Quadrant, Task)> data;
  final AddTaskCb addTask;
  final EditTaskCb editTask;
  final DeleteTaskCb deleteTask;
  final MoveTaskCb moveTask;
  final CompleteTaskCb completeTask;

  List<(Quadrant, Task)> _sorted() {
    final copy = [...data];
    copy.sort((a, b) {
      final ta = a.$2, tb = b.$2;
      if (ta.completed != tb.completed) return ta.completed ? 1 : -1;
      return compareDue(ta.due, tb.due);
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _sorted();

    return Scaffold(
      appBar: AppBar(title: const Text('タスク一覧')), // ← 必要なら「すべてのタスク」から変更
      body: sorted.isEmpty
          ? const Center(child: Text('タスクなし'))
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade300),
              itemBuilder: (context, index) {
                final (q, t) = sorted[index];
                return Dismissible(
                  key: ValueKey('all_${t.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 36),
                    color: Colors.red.withOpacity(0.85),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) => showDeleteConfirmDialog(context, t.title),
                  onDismissed: (_) => deleteTask(q, t),
                  child: buildTaskTile(
                    context,
                    q: q,
                    t: t,
                    onTapDetail: () => showTaskDetailDialog(
                      context,
                      q: q,
                      t: t,
                      editTask: editTask,
                      deleteTask: deleteTask,
                      moveTask: moveTask,
                      addTask: addTask,
                    ),
                    onToggleComplete: () async {
                      final toCompleted = !t.completed;
                      final ok = await showToggleCompleteConfirmDialog(
                        context,
                        title: t.title,
                        toCompleted: toCompleted,
                      );
                      if (!ok) return;
                      completeTask(q, t);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(toCompleted ? '完了にしました: ${t.title}' : '未完了に戻しました: ${t.title}')),
                      );
                    },
                    showTags: true,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('タスク追加'),
        onPressed: () => openTaskDialog(
          context,
          addTask: addTask,
          editTask: editTask,
          moveTask: moveTask,
        ),
      ),
    );
  }
}
