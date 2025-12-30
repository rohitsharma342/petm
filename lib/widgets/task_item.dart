import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/pet.dart';
import '../utils/constants.dart';

class TaskItem extends StatefulWidget {
  final Task task;
  final Pet? pet;
  final VoidCallback? onToggle;
  final VoidCallback? onTap;

  const TaskItem({
    Key? key,
    required this.task,
    this.pet,
    this.onToggle,
    this.onTap,
  }) : super(key: key);

  @override
  State<TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTap() {
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');
    final isOverdue = widget.task.scheduledTime.isBefore(DateTime.now()) &&
        !widget.task.isCompleted;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(
                color: widget.task.isCompleted
                    ? AppConstants.successColor.withOpacity(0.3)
                    : isOverdue
                        ? AppConstants.errorColor.withOpacity(0.3)
                        : Colors.grey.shade200,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                onTap: _onTap,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          widget.onToggle?.call();
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.task.isCompleted
                                ? AppConstants.successColor
                                : Colors.transparent,
                            border: Border.all(
                              color: widget.task.isCompleted
                                  ? AppConstants.successColor
                                  : Colors.grey.shade400,
                              width: 2,
                            ),
                          ),
                          child: widget.task.isCompleted
                              ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.task.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: widget.task.isCompleted
                                    ? AppConstants.subtitleColor
                                    : AppConstants.textColor,
                                decoration: widget.task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  _getTaskIcon(widget.task.type),
                                  size: 14,
                                  color: AppConstants.subtitleColor,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  widget.task.type,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppConstants.subtitleColor,
                                  ),
                                ),
                                if (widget.pet != null) ...<Widget>[
                                  SizedBox(width: 8),
                                  Text(
                                    '•',
                                    style: TextStyle(
                                      color: AppConstants.subtitleColor,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    widget.pet!.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppConstants.subtitleColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            timeFormat.format(widget.task.scheduledTime),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isOverdue && !widget.task.isCompleted
                                  ? AppConstants.errorColor
                                  : AppConstants.textColor,
                            ),
                          ),
                          if (widget.task.repeatFrequency != 'Never') ...<Widget>[
                            SizedBox(height: 2),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppConstants.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                widget.task.repeatFrequency,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppConstants.primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getTaskIcon(String taskType) {
    switch (taskType.toLowerCase()) {
      case 'feeding':
        return Icons.restaurant;
      case 'walking':
        return Icons.directions_walk;
      case 'grooming':
        return Icons.content_cut;
      case 'medicine':
        return Icons.medical_services;
      case 'training':
        return Icons.school;
      case 'playing':
        return Icons.sports_tennis;
      default:
        return Icons.task_alt;
    }
  }
}