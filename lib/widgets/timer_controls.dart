import 'package:flutter/material.dart' show Icons;
import 'package:flutter/cupertino.dart';
import '../utils/constants.dart';

class TimerControls extends StatelessWidget {
  final bool isRunning;
  final VoidCallback onStartPause;
  final VoidCallback onReset;
  final VoidCallback onSkip;

  const TimerControls({
    super.key,
    required this.isRunning,
    required this.onStartPause,
    required this.onReset,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onStartPause,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRunning ? AppConstants.shortBreakColor : AppConstants.focusColor,
              boxShadow: [
                BoxShadow(
                  color: (isRunning ? AppConstants.shortBreakColor : AppConstants.focusColor)
                      .withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: CupertinoColors.white,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TextButton(label: '跳过', onTap: onSkip),
            const SizedBox(width: 32),
            _TextButton(label: '重置', onTap: onReset),
          ],
        ),
      ],
    );
  }
}

class _TextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TextButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppConstants.textSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
