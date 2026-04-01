import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';

class WeeklyRoutineScreen extends StatefulWidget {
  final PlantIdentification plant;
  final Map<String, dynamic>? routineData;

  const WeeklyRoutineScreen({
    super.key,
    required this.plant,
    this.routineData,
  });

  @override
  State<WeeklyRoutineScreen> createState() => _WeeklyRoutineScreenState();
}

class _WeeklyRoutineScreenState extends State<WeeklyRoutineScreen> {
  int _selectedDayIndex = 0;

  static const List<String> _dayNames = [
    'ראשון', 'שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת'
  ];

  // Day types for color-coding
  static const List<_DayType> _defaultDayTypes = [
    _DayType.watering,   // ראשון
    _DayType.inspection, // שני
    _DayType.fertilizing,// שלישי
    _DayType.none,       // רביעי
    _DayType.cleaning,   // חמישי
    _DayType.watering,   // שישי
    _DayType.none,       // שבת
  ];

  late List<_DayType> _dayTypes;
  late List<List<_WeeklyTask>> _dayTasks;
  late List<bool> _taskDone;

  @override
  void initState() {
    super.initState();
    _buildWeeklyData();
  }

  void _buildWeeklyData() {
    _dayTypes = List.from(_defaultDayTypes);
    _dayTasks = List.generate(7, (_) => <_WeeklyTask>[]);

    final raw = widget.routineData?['weeklyRoutine'] as List?;
    if (raw != null && raw.isNotEmpty) {
      for (final item in raw.cast<Map<String, dynamic>>()) {
        final dayName = item['day'] as String? ?? '';
        final idx = _dayNames.indexWhere(
          (d) => dayName.contains(d) || d.contains(dayName),
        );
        if (idx >= 0) {
          _dayTasks[idx].add(_WeeklyTask(
            task: item['task'] as String? ?? '',
            duration: item['duration'] as String? ?? '',
            done: false,
          ));
        }
      }
    } else {
      // Mock fallback
      _dayTasks[0] = [
        _WeeklyTask(task: 'השקיה מעמיקה', duration: '10 דקות'),
        _WeeklyTask(task: 'בדיקת ניקוז', duration: '5 דקות'),
      ];
      _dayTasks[1] = [
        _WeeklyTask(task: 'בדיקת בריאות כללית', duration: '15 דקות'),
      ];
      _dayTasks[2] = [
        _WeeklyTask(task: 'דישון שבועי', duration: '5 דקות'),
        _WeeklyTask(task: 'בדיקת עלים לאחר דישון', duration: '3 דקות'),
      ];
      _dayTasks[3] = [];
      _dayTasks[4] = [
        _WeeklyTask(task: 'ניקוי העלים', duration: '10 דקות'),
        _WeeklyTask(task: 'ניקוי עציץ', duration: '5 דקות'),
      ];
      _dayTasks[5] = [
        _WeeklyTask(task: 'השקיה קלה', duration: '5 דקות'),
      ];
      _dayTasks[6] = [];
    }

    _taskDone = List.generate(
      _dayTasks.fold(0, (sum, list) => sum + list.length),
      (_) => false,
    );
  }

  Color _dayColor(_DayType type) {
    switch (type) {
      case _DayType.watering:
        return const Color(0xFF1976D2);
      case _DayType.fertilizing:
        return const Color(0xFFF57C00);
      case _DayType.cleaning:
        return AppColors.primary;
      case _DayType.inspection:
        return const Color(0xFF7B1FA2);
      case _DayType.none:
        return AppColors.textHint;
    }
  }

  String _dayTypeLabel(_DayType type) {
    switch (type) {
      case _DayType.watering:
        return AppStrings.wateringDay;
      case _DayType.fertilizing:
        return AppStrings.fertilizingDay;
      case _DayType.cleaning:
        return AppStrings.cleaningDay;
      case _DayType.inspection:
        return AppStrings.inspectionDay;
      case _DayType.none:
        return 'יום מנוחה';
    }
  }

  IconData _dayTypeIcon(_DayType type) {
    switch (type) {
      case _DayType.watering:
        return Icons.water_drop_rounded;
      case _DayType.fertilizing:
        return Icons.science_rounded;
      case _DayType.cleaning:
        return Icons.cleaning_services_rounded;
      case _DayType.inspection:
        return Icons.search_rounded;
      case _DayType.none:
        return Icons.self_improvement_rounded;
    }
  }

  // Flat index into task done list
  int _taskFlatIndex(int dayIdx, int taskIdx) {
    int offset = 0;
    for (int i = 0; i < dayIdx; i++) {
      offset += _dayTasks[i].length;
    }
    return offset + taskIdx;
  }

  void _toggleTask(int dayIdx, int taskIdx) {
    final flat = _taskFlatIndex(dayIdx, taskIdx);
    if (flat < _taskDone.length) {
      setState(() => _taskDone[flat] = !_taskDone[flat]);
    }
  }

  bool _isTaskDone(int dayIdx, int taskIdx) {
    final flat = _taskFlatIndex(dayIdx, taskIdx);
    return flat < _taskDone.length ? _taskDone[flat] : false;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(AppStrings.weeklyRoutineTitle, style: AppTextStyles.appBarTitle),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: Column(
          children: [
            _buildDaySelector(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSelectedDayHeader(),
                    const SizedBox(height: 16),
                    _buildTasksForDay(_selectedDayIndex),
                    const SizedBox(height: 24),
                    _buildLegend(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaySelector() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 16),
      child: SizedBox(
        height: 82,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
          itemCount: 7,
          itemBuilder: (context, index) {
            final isSelected = index == _selectedDayIndex;
            final type = _dayTypes[index];
            final color = _dayColor(type);
            final hasTasks = _dayTasks[index].isNotEmpty;

            return GestureDetector(
              onTap: () => setState(() => _selectedDayIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsetsDirectional.only(end: 10),
                width: 68,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _dayNames[index],
                      style: AppTextStyles.titleSmall.copyWith(
                        color: isSelected ? AppColors.textPrimary : Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isSelected ? color.withOpacity(0.15) : color.withOpacity(0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_dayTypeIcon(type),
                          size: 15,
                          color: isSelected ? color : Colors.white),
                    ),
                    if (hasTasks) ...[
                      const SizedBox(height: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isSelected ? color : Colors.white.withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSelectedDayHeader() {
    final type = _dayTypes[_selectedDayIndex];
    final color = _dayColor(type);
    final tasks = _dayTasks[_selectedDayIndex];
    final doneCount = tasks
        .asMap()
        .entries
        .where((e) => _isTaskDone(_selectedDayIndex, e.key))
        .length;

    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsetsDirectional.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(_dayTypeIcon(type), color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'יום ${_dayNames[_selectedDayIndex]}',
                  style: AppTextStyles.headlineSmall,
                ),
                Text(
                  _dayTypeLabel(type),
                  style: AppTextStyles.bodySmall.copyWith(color: color),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$doneCount/${tasks.length}',
                style: AppTextStyles.titleLarge.copyWith(color: color),
              ),
              Text(
                'הושלמו',
                style: AppTextStyles.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTasksForDay(int dayIndex) {
    final tasks = _dayTasks[dayIndex];
    final color = _dayColor(_dayTypes[dayIndex]);

    if (tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.self_improvement_rounded,
                  size: 56, color: AppColors.textHint.withOpacity(0.5)),
              const SizedBox(height: 12),
              Text('יום מנוחה לצמח', style: AppTextStyles.bodyMedium),
              const SizedBox(height: 4),
              Text('אין משימות מתוכננות להיום',
                  style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      );
    }

    return Column(
      children: tasks.asMap().entries.map((entry) {
        final idx = entry.key;
        final task = entry.value;
        final done = _isTaskDone(dayIndex, idx);
        return _buildWeeklyTaskItem(task, done, color, () => _toggleTask(dayIndex, idx));
      }).toList(),
    );
  }

  Widget _buildWeeklyTaskItem(
    _WeeklyTask task,
    bool done,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      decoration: BoxDecoration(
        color: done ? AppColors.success.withOpacity(0.07) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: done ? AppColors.success.withOpacity(0.3) : AppColors.borderLight,
        ),
        boxShadow: done
            ? []
            : [BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: done ? AppColors.success.withOpacity(0.15) : color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: done ? AppColors.success : color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.task,
                      style: AppTextStyles.titleMedium.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? AppColors.textHint : AppColors.textPrimary,
                      ),
                    ),
                    if (task.duration.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.timer_outlined,
                              size: 13, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Text(task.duration, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (done)
                const Icon(Icons.check_rounded, color: AppColors.success, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    final legendItems = [
      _LegendItem(
          label: AppStrings.wateringDay, color: const Color(0xFF1976D2), icon: Icons.water_drop_rounded),
      _LegendItem(
          label: AppStrings.fertilizingDay, color: const Color(0xFFF57C00), icon: Icons.science_rounded),
      _LegendItem(
          label: AppStrings.cleaningDay, color: AppColors.primary, icon: Icons.cleaning_services_rounded),
      _LegendItem(
          label: AppStrings.inspectionDay, color: const Color(0xFF7B1FA2), icon: Icons.search_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('מקרא', style: AppTextStyles.sectionHeader),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: legendItems
              .map((item) => _buildLegendChip(item))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildLegendChip(_LegendItem item) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 14, 6),
      decoration: BoxDecoration(
        color: item.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: item.color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(item.icon, color: item.color, size: 14),
          const SizedBox(width: 6),
          Text(item.label,
              style: AppTextStyles.labelMedium.copyWith(color: item.color)),
        ],
      ),
    );
  }
}

enum _DayType { watering, fertilizing, cleaning, inspection, none }

class _WeeklyTask {
  final String task;
  final String duration;
  bool done;

  _WeeklyTask({required this.task, required this.duration, this.done = false});
}

class _LegendItem {
  final String label;
  final Color color;
  final IconData icon;

  const _LegendItem({required this.label, required this.color, required this.icon});
}
