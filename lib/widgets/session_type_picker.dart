import 'package:flutter/material.dart' show Icons;
import 'package:flutter/cupertino.dart';
import '../providers/timer_provider.dart';
import '../utils/constants.dart';

class SessionTypePicker extends StatelessWidget {
  final TimerPhase selectedPhase;
  final ValueChanged<TimerPhase> onChanged;

  const SessionTypePicker({
    super.key,
    required this.selectedPhase,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppConstants.ringBgColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPill(Icons.bolt, '专注', TimerPhase.focus),
          _buildPill(Icons.self_improvement_outlined, '短休', TimerPhase.shortBreak),
          _buildPill(Icons.bedtime_outlined, '长休', TimerPhase.longBreak),
        ],
      ),
    );
  }

  Widget _buildPill(IconData icon, String label, TimerPhase phase) {
    final selected = phase == selectedPhase;

    Color activeColor;
    if (phase == TimerPhase.focus) {
      activeColor = AppConstants.focusColor;
    } else if (phase == TimerPhase.shortBreak) {
      activeColor = AppConstants.shortBreakColor;
    } else {
      activeColor = AppConstants.longBreakColor;
    }

    return GestureDetector(
      onTap: () => onChanged(phase),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? activeColor : const Color(0x00000000),
          borderRadius: BorderRadius.circular(21),
          boxShadow: selected
              ? [BoxShadow(color: activeColor.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? CupertinoColors.white : AppConstants.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? CupertinoColors.white : AppConstants.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
