import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';

class DailyRoutineScreen extends StatefulWidget {
  final PlantIdentification plant;
  final Map<String, dynamic>? routineData;

  const DailyRoutineScreen({
    super.key,
    required this.plant,
    this.routineData,
  });

  @override
  State<DailyRoutineScreen> createState() => _DailyRoutineScreenState();
}

class _DailyRoutineScreenState extends State<DailyRoutineScreen> {
  late List<_TaskItem> _tasks;

  static const Color _morningColor = Color(0xFFFFA726);
  static const Color _afternoonColor = Color(0xFF42A5F5);
  static const Color _eveningColor = Color(0xFF7E57C2);

  @override
  void initState() {
    super.initState();
    _tasks = _buildTasks();
  }

  List<_TaskItem> _buildTasks() {
    final raw = widget.routineData?['dailyRoutine'] as List?;
    if (raw != null && raw.isNotEmpty) {
      return raw
          .cast<Map<String, dynamic>>()
          .map((t) => _TaskItem(
                task: t['task'] as String? ?? '',
                time: t['time'] as String? ?? 'בוקר',
                duration: t['duration'] as String? ?? '5 דקות',
                priority: t['priority'] as String? ?? 'medium',
              ))
          .toList();
    }

    // Mock fallback
    return [
      _TaskItem(task: AppStrings.checkWater, time: 'בוקר', duration: '2 דקות', priority: 'high'),
      _TaskItem(task: AppStrings.checkLeaves, time: 'בוקר', duration: '3 דקות', priority: 'medium'),
      _TaskItem(task: AppStrings.checkSunlight, time: 'בוקר', duration: '1 דקה', priority: 'medium'),
      _TaskItem(task: 'השקיה אם נדרש', time: 'צהריים', duration: '5 דקות', priority: 'high'),
      _TaskItem(task: AppStrings.removeDeadLeaves, time: 'ערב', duration: '3 דקות', priority: 'low'),
      _TaskItem(task: 'רשום ביומן', time: 'ערב', duration: '2 דקות', priority: 'low'),
    ];
  }

  List<_TaskItem> _tasksForTime(String time) =>
      _tasks.where((t) => t.time == time).toList();

  int get _completedCount => _tasks.where((t) => t.done).length;
  double get _progress => _tasks.isEmpty ? 0 : _completedCount / _tasks.length;
  bool get _allDone => _tasks.isNotEmpty && _completedCount == _tasks.length;

  void _toggleTask(int index) {
    setState(() => _tasks[index].done = !_tasks[index].done);
  }

  void _resetAll() {
    setState(() {
      for (final t in _tasks) {
        t.done = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(AppStrings.dailyRoutineTitle, style: AppTextStyles.appBarTitle),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            onPressed: () => context.pop(),
          ),
          actions: [
            TextButton.icon(
              onPressed: _resetAll,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
              label: const Text('אפס הכל', style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
          ],
        ),
        body: Column(
          children: [
            _buildProgressHeader(),
            if (_allDone) _buildCelebrationBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTimeSection('בוקר', _tasksForTime('בוקר'), _morningColor,
                        Icons.wb_sunny_rounded, 'בוקר'),
                    const SizedBox(height: 16),
                    _buildTimeSection('צהריים', _tasksForTime('צהריים'), _afternoonColor,
                        Icons.wb_cloudy_rounded, 'צהריים'),
                    const SizedBox(height: 16),
                    _buildTimeSection('ערב', _tasksForTime('ערב'), _eveningColor,
                        Icons.nightlight_round, 'ערב'),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    final percent = (_progress * 100).round();
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_completedCount/${_tasks.length} משימות הושלמו',
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              ),
              Text(
                '$percent%',
                style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCelebrationBanner() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.elasticOut,
      margin: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('🌿', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.allTasksCompleted,
              style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
            ),
          ),
          const Icon(Icons.celebration_rounded, color: Colors.white, size: 24),
        ],
      ),
    );
  }

  Widget _buildTimeSection(
    String label,
    List<_TaskItem> tasks,
    Color color,
    IconData icon,
    String timeKey,
  ) {
    if (tasks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.titleMedium.copyWith(color: color),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tasks.length} משימות',
                  style: AppTextStyles.labelSmall.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...tasks.asMap().entries.map((entry) {
          final globalIndex = _tasks.indexOf(entry.value);
          return _buildTaskItem(entry.value, globalIndex, color);
        }),
      ],
    );
  }

  Widget _buildTaskItem(_TaskItem task, int index, Color sectionColor) {
    final priorityColor = task.priority == 'high'
        ? AppColors.error
        : task.priority == 'medium'
            ? AppColors.accent
            : AppColors.textHint;

    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      decoration: BoxDecoration(
        color: task.done
            ? AppColors.success.withOpacity(0.08)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: task.done
              ? AppColors.success.withOpacity(0.3)
              : AppColors.borderLight,
        ),
        boxShadow: task.done
            ? []
            : [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: InkWell(
        onTap: () => _toggleTask(index),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
          child: Row(
            children: [
              // Checkbox
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: task.done ? AppColors.success : Colors.transparent,
                  border: Border.all(
                    color: task.done ? AppColors.success : AppColors.border,
                    width: 2,
                  ),
                  shape: BoxShape.circle,
                ),
                child: task.done
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                    : null,
              ),
              const SizedBox(width: 12),
              // Task info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.task,
                      style: AppTextStyles.titleMedium.copyWith(
                        decoration: task.done ? TextDecoration.lineThrough : null,
                        color: task.done ? AppColors.textHint : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // Duration badge
                        Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: sectionColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.timer_outlined,
                                  size: 12, color: sectionColor),
                              const SizedBox(width: 3),
                              Text(task.duration,
                                  style: AppTextStyles.labelSmall
                                      .copyWith(color: sectionColor)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Priority indicator
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: priorityColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          task.priority == 'high'
                              ? 'דחוף'
                              : task.priority == 'medium'
                                  ? 'בינוני'
                                  : 'נמוך',
                          style: AppTextStyles.labelSmall
                              .copyWith(color: priorityColor),
                        ),
                      ],
                    ),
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

class _TaskItem {
  final String task;
  final String time;
  final String duration;
  final String priority;
  bool done;

  _TaskItem({
    required this.task,
    required this.time,
    required this.duration,
    required this.priority,
    this.done = false,
  });
}
