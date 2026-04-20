import 'package:flutter/material.dart';
import '../config/app_theme.dart';

class TaskTile extends StatefulWidget {
  final String title;
  final String? subtitle;
  final bool isCompleted;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onDismissed;

  const TaskTile({
    super.key,
    required this.title,
    this.subtitle,
    this.isCompleted = false,
    this.onToggle,
    this.onDismissed,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('${widget.title}_${widget.hashCode}'),
      direction: widget.onDismissed != null
          ? DismissDirection.endToStart
          : DismissDirection.none,
      onDismissed: (_) => widget.onDismissed?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline_rounded, color: AppColors.error),
      ),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: widget.isCompleted
                ? AppColors.primarySurface.withOpacity(0.5)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.isCompleted
                  ? AppColors.primary.withOpacity(0.2)
                  : AppColors.divider,
              width: 1,
            ),
            boxShadow: widget.isCompleted
                ? []
                : [
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  _controller.forward().then((_) => _controller.reverse());
                  widget.onToggle?.call(!widget.isCompleted);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isCompleted ? AppColors.primary : Colors.transparent,
                    border: Border.all(
                      color: widget.isCompleted ? AppColors.primary : AppColors.textTertiary,
                      width: 2,
                    ),
                  ),
                  child: widget.isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 300),
                      style: AppTextStyles.bodyLarge.copyWith(
                        decoration: widget.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: widget.isCompleted
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      child: Text(widget.title),
                    ),
                    if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        style: AppTextStyles.bodySmall.copyWith(
                          decoration: widget.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: widget.isCompleted
                              ? AppColors.textTertiary.withOpacity(0.6)
                              : AppColors.textSecondary,
                        ),
                        child: Text(widget.subtitle!),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
