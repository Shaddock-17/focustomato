import 'package:flutter/material.dart' show Icons;
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import '../widgets/task_tile.dart';
import '../utils/constants.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<TaskProvider>().loadTasks(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppConstants.bgColor,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('任务', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
        trailing: _AddButton(),
        border: null,
        backgroundColor: AppConstants.bgColor,
      ),
      child: SafeArea(
        child: Consumer<TaskProvider>(
          builder: (context, provider, _) {
            final active = provider.activeTasks;
            final done = provider.completedTasks;

            if (active.isEmpty && done.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 44, color: AppConstants.textSecondary.withValues(alpha: 0.3)),
                    const SizedBox(height: 12),
                    const Text('添加你的第一个任务', style: TextStyle(fontSize: 14, color: AppConstants.textSecondary)),
                  ],
                ),
              );
            }

            return ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                if (active.isNotEmpty) ...[
                  _SectionHeader('进行中', active.length),
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    decoration: BoxDecoration(
                      color: AppConstants.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: active.map((t) => _taskTile(t, provider)).toList(),
                    ),
                  ),
                ],
                if (done.isNotEmpty) ...[
                  _SectionHeader('已完成', done.length),
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    decoration: BoxDecoration(
                      color: AppConstants.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: done.map((t) => _taskTile(t, provider)).toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _taskTile(Task task, TaskProvider provider) {
    return TaskTile(
      task: task,
      onTap: () => context.read<TimerProvider>().setSelectedTaskId(task.id!),
      onToggle: () => provider.toggleTask(task),
      onDelete: () => provider.deleteTask(task.id!),
      onEdit: () => _editDialog(task),
    );
  }

  void _editDialog(Task task) {
    final ctrl = TextEditingController(text: task.title);
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('编辑任务'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(controller: ctrl, autofocus: true, placeholder: '任务名称'),
        ),
        actions: [
          CupertinoDialogAction(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          CupertinoDialogAction(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                task.title = ctrl.text.trim();
                context.read<TaskProvider>().updateTask(task);
              }
              Navigator.pop(ctx);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader(this.title, this.count);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppConstants.textSecondary, letterSpacing: 0.8)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppConstants.ringBgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('$count', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppConstants.textSecondary)),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final ctrl = TextEditingController();
        showCupertinoDialog(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('新建任务'),
            content: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: CupertinoTextField(controller: ctrl, autofocus: true, placeholder: '任务名称'),
            ),
            actions: [
              CupertinoDialogAction(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
              CupertinoDialogAction(
                onPressed: () {
                  if (ctrl.text.trim().isNotEmpty) {
                    context.read<TaskProvider>().addTask(ctrl.text.trim());
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('添加'),
              ),
            ],
          ),
        );
      },
      child: const Icon(Icons.add_circle, color: AppConstants.focusColor, size: 24),
    );
  }
}
