import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/dialogs.dart';
import '../widgets/common.dart';

class AllListPage extends StatelessWidget {
  const AllListPage({
    super.key,
    required this.data,
    required this.addTask,
    required this.editTask,
    required this.deleteTask,
    required this.moveTask,
  });

  final List<(Quadrant, Task)> data;
  final AddTaskCb addTask;
  final EditTaskCb editTask;
  final DeleteTaskCb deleteTask;
  final MoveTaskCb moveTask;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('タスク一覧')),
      body: data.isEmpty
          ? const Center(child: Text('タスクなし'))
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              itemCount: data.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade300),
              itemBuilder: (context, index) {
                final (q, t) = data[index];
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
