import 'package:flutter/material.dart' show Icons;
import 'package:flutter/cupertino.dart';
import '../models/task.dart';
import '../utils/constants.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoContextMenu(
      actions: [
        CupertinoContextMenuAction(
          onPressed: onEdit,
          trailingIcon: Icons.edit_outlined,
          child: const Text('编辑'),
        ),
        CupertinoContextMenuAction(
          onPressed: onDelete,
          isDestructiveAction: true,
          trailingIcon: Icons.delete_outline,
          child: const Text('删除'),
        ),
      ],
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: const BoxDecoration(
            color: AppConstants.cardColor,
            border: Border(bottom: BorderSide(color: AppConstants.dividerColor, width: 0.5)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: task.isCompleted ? AppConstants.shortBreakColor : AppConstants.ringBgColor,
                      width: 1.5,
                    ),
                    color: task.isCompleted ? AppConstants.shortBreakColor : const Color(0x00000000),
                  ),
                  child: task.isCompleted
                      ? const Icon(Icons.check, size: 13, color: CupertinoColors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppConstants.textPrimary,
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${task.pomodoroCount} / ${task.estimatedPomodoros} 番茄',
                      style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.more_horiz, size: 18, color: AppConstants.textSecondary.withValues(alpha: 0.4)),
            ],
          ),
        ),
      ),
    );
  }
}
