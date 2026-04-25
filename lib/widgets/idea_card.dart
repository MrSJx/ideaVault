import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/idea.dart';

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
              ? const Color(0xFF1A3329)
              : const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted
                ? const Color(0xFF2ECC71).withOpacity(0.35)
                : const Color(0xFF30363D),
            width: 1.2,
          ),
          boxShadow: isCompleted
              ? [
                  BoxShadow(
                    color: const Color(0xFF2ECC71).withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Dismissible(
          key: Key(idea.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF3D1515),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete_outline_rounded,
                color: Color(0xFFE57373), size: 24),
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
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          height: 1.5,
                          color: isCompleted
                              ? const Color(0xFF6EE4A0)
                              : const Color(0xFFE6EDF3),
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: const Color(0xFF6EE4A0),
                        ),
                        child: Text(idea.text),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: isCompleted
                                ? const Color(0xFF4CAF50).withOpacity(0.6)
                                : const Color(0xFF8B949E),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('MMM d · h:mm a').format(idea.createdAt),
                            style: GoogleFonts.dmMono(
                              fontSize: 11,
                              color: isCompleted
                                  ? const Color(0xFF4CAF50).withOpacity(0.6)
                                  : const Color(0xFF8B949E),
                            ),
                          ),
                          if (isCompleted) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFF2ECC71).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Done',
                                style: GoogleFonts.dmSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF6EE4A0),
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
              ? const Color(0xFF2ECC71)
              : Colors.transparent,
          border: Border.all(
            color: isCompleted
                ? const Color(0xFF2ECC71)
                : const Color(0xFF484F58),
            width: 1.8,
          ),
        ),
        child: isCompleted
            ? const Icon(Icons.check_rounded,
                size: 15, color: Color(0xFF0D1117))
            : null,
      ),
    );
  }
}
