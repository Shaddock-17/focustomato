import 'package:flutter/material.dart' show Icons;
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/circular_timer.dart';
import '../widgets/timer_controls.dart';
import '../widgets/session_type_picker.dart';
import '../utils/constants.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppConstants.bgColor,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('FocusTomato', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, letterSpacing: 0.5)),
        border: null,
        backgroundColor: AppConstants.bgColor,
      ),
      child: SafeArea(
        child: Consumer<TimerProvider>(
          builder: (context, timer, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight;
                final timerSize = (h * 0.40).clamp(200.0, 300.0);

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: h),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          SessionTypePicker(
                            selectedPhase: timer.phase,
                            onChanged: (phase) => timer.selectPhase(phase),
                          ),
                          SizedBox(height: h * 0.06),
                          Center(
                            child: SizedBox(
                              width: timerSize,
                              height: timerSize,
                              child: CircularTimer(
                                progress: timer.progress,
                                remainingSeconds: timer.remainingSeconds,
                                label: timer.phaseLabel,
                                color: timer.phaseColor,
                                isRunning: timer.isRunning,
                              ),
                            ),
                          ),
                          SizedBox(height: h * 0.05),
                          _TaskSelector(timer: timer),
                          SizedBox(height: h * 0.06),
                          TimerControls(
                            isRunning: timer.isRunning,
                            onStartPause: () => timer.isRunning ? timer.pause() : timer.start(),
                            onReset: () => timer.reset(),
                            onSkip: () => timer.skip(),
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TaskSelector extends StatelessWidget {
  final TimerProvider timer;
  const _TaskSelector({required this.timer});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().activeTasks;
    final selected = tasks.where((t) => t.id == timer.selectedTaskId).firstOrNull;

    return GestureDetector(
      onTap: () => _showPicker(context, tasks),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppConstants.cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.label_outline, size: 15, color: selected != null ? AppConstants.focusColor : AppConstants.textSecondary),
            const SizedBox(width: 6),
            Text(
              selected?.title ?? '关联任务',
              style: TextStyle(
                fontSize: 13,
                color: selected != null ? AppConstants.textPrimary : AppConstants.textSecondary,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.keyboard_arrow_down, size: 12, color: AppConstants.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context, List tasks) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('关联任务'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () { timer.setSelectedTaskId(null); Navigator.pop(ctx); },
            child: const Text('不关联'),
          ),
          ...tasks.map((task) => CupertinoActionSheetAction(
                onPressed: () { timer.setSelectedTaskId(task.id); Navigator.pop(ctx); },
                child: Text(task.title),
              )),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx), isDefaultAction: true,
          child: const Text('取消'),
        ),
      ),
    );
  }
}
