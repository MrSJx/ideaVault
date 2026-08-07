import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/idea.dart';
import '../theme/app_theme.dart';

class IdeaCard extends StatelessWidget {
  final Idea idea;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final int index;

  const IdeaCard({
    super.key,
    required this.idea,
    required this.onToggle,
    required this.onDelete,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final isCompleted = idea.isCompleted;

    return Animate(
      effects: [
        FadeEffect(duration: 300.ms, delay: (index * 60).ms),
        SlideEffect(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
          duration: 350.ms,
          delay: (index * 60).ms,
          curve: Curves.easeOut,
        ),
      ],
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isCompleted
              ? (isDark ? AppColors.darkSurface : AppColors.ivory)
              : AppTheme.surface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted
                ? AppColors.terracotta.withValues(alpha: 0.35)
                : AppTheme.border(context),
            width: 1.2,
          ),
          boxShadow: isCompleted
              ? [
                  BoxShadow(
                    color: AppColors.terracotta.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Dismissible(
          key: Key(idea.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppColors.errorCrimson.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete_outline_rounded,
                color: AppColors.errorCrimson, size: 24),
          ),
          onDismissed: (_) => onDelete(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckCircle(isCompleted: isCompleted, onTap: onToggle),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        style: AppTheme.headline(context).copyWith(
                          fontSize: 20,
                          height: 1.3,
                          color: isCompleted
                              ? AppTheme.textSecondary(context)
                              : AppTheme.textPrimary(context),
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: AppTheme.textSecondary(context),
                        ),
                        child: Text(idea.text),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: AppTheme.textTertiary(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('MMM d · h:mm a').format(idea.createdAt),
                            style: AppTheme.sans(context).copyWith(
                              fontSize: 12,
                              color: AppTheme.textTertiary(context),
                            ),
                          ),
                          if (isCompleted) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.terracotta.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Done',
                                style: AppTheme.sans(context).copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.terracotta,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  final bool isCompleted;
  final VoidCallback onTap;

  const _CheckCircle({required this.isCompleted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 26,
        height: 26,
        margin: const EdgeInsets.only(top: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isCompleted
              ? AppColors.terracotta
              : Colors.transparent,
          border: Border.all(
            color: isCompleted
                ? AppColors.terracotta
                : AppTheme.textTertiary(context),
            width: 1.8,
          ),
        ),
        child: isCompleted
            ? const Icon(Icons.check_rounded,
                size: 16, color: AppColors.ivory)
            : null,
      ),
    );
  }
}
