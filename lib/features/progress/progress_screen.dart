import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/diary_entry.dart';
import '../../core/models/plant_identification.dart';
import '../../core/services/storage_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<PlantIdentification> _plants = [];
  List<DiaryEntry> _diaryEntries = [];
  List<ProgressMilestone> _milestones = [];
  bool _isLoading = true;
  PlantIdentification? _selectedFilterPlant; // null = show all

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      StorageService.getIdentifications(),
      StorageService.getDiaryEntries(),
      StorageService.getMilestones(),
    ]);
    if (mounted) {
      setState(() {
        _plants = results[0] as List<PlantIdentification>;
        _diaryEntries = results[1] as List<DiaryEntry>;
        _milestones = results[2] as List<ProgressMilestone>;
        _isLoading = false;
      });
    }
  }

  List<ProgressMilestone> get _filteredMilestones {
    if (_selectedFilterPlant == null) return _milestones;
    return _milestones
        .where((m) => m.plantId == _selectedFilterPlant!.id)
        .toList();
  }

  Future<void> _deleteMilestone(String id) async {
    await StorageService.deleteMilestone(id);
    setState(() => _milestones.removeWhere((m) => m.id == id));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('אבן הדרך נמחקה',
              textDirection: TextDirection.rtl,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showAddMilestoneSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddMilestoneSheet(
        plants: _plants,
        onSaved: _loadData,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(AppStrings.progressTitle, style: AppTextStyles.appBarTitle),
          backgroundColor: AppColors.primary,
          centerTitle: true,
          elevation: 0,
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddMilestoneSheet,
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add_rounded, color: Colors.white),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadData,
                child: CustomScrollView(
                  slivers: [
                    // Stats row
                    SliverToBoxAdapter(child: _buildStatsRow()),
                    // Plant filter
                    SliverToBoxAdapter(child: _buildFilterDropdown()),
                    // Milestones section header
                    SliverToBoxAdapter(child: _buildMilestonesHeader()),
                    // Timeline or empty state
                    if (_filteredMilestones.isEmpty)
                      SliverToBoxAdapter(child: _buildEmptyMilestones())
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildTimelineItem(
                              _filteredMilestones[index],
                              index,
                              _filteredMilestones.length),
                          childCount: _filteredMilestones.length,
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'סה"כ צמחים',
              value: '${_plants.length}',
              icon: Icons.eco_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              label: 'רשומות יומן',
              value: '${_diaryEntries.length}',
              icon: Icons.book_rounded,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              label: 'אבני דרך',
              value: '${_milestones.length}',
              icon: Icons.flag_rounded,
              color: AppColors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
      child: DropdownButtonFormField<PlantIdentification?>(
        value: _selectedFilterPlant,
        isExpanded: true,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.cardBackground,
          contentPadding:
              const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.borderLight),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.borderLight),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          prefixIcon: const Icon(Icons.filter_list_rounded,
              color: AppColors.primary, size: 20),
        ),
        items: [
          DropdownMenuItem<PlantIdentification?>(
            value: null,
            child: Text('כל הצמחים',
                style: AppTextStyles.bodyMedium,
                textDirection: TextDirection.rtl),
          ),
          ..._plants.map((p) => DropdownMenuItem<PlantIdentification?>(
                value: p,
                child: Text(p.name,
                    style: AppTextStyles.bodyMedium,
                    textDirection: TextDirection.rtl),
              )),
        ],
        onChanged: (v) => setState(() => _selectedFilterPlant = v),
      ),
    );
  }

  Widget _buildMilestonesHeader() {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 8),
      child: Row(
        children: [
          const Icon(Icons.flag_rounded, color: AppColors.primary, size: 22),
          const SizedBox(width: 8),
          Text(AppStrings.milestones, style: AppTextStyles.sectionHeader),
          const Spacer(),
          if (_filteredMilestones.isNotEmpty)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.chipBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.chipBorder),
              ),
              child: Text(
                '${_filteredMilestones.length}',
                style: AppTextStyles.chipText,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
      ProgressMilestone milestone, int index, int total) {
    final isLast = index == total - 1;
    final dotColor = _milestoneColor(milestone.type);
    final icon = _milestoneIcon(milestone.type);

    return Dismissible(
      key: ValueKey(milestone.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        margin:
            const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsetsDirectional.only(end: 20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_rounded, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text('מחק',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text('מחיקת אבן דרך',
                  style: AppTextStyles.headlineSmall),
              content: Text('האם למחוק את "${milestone.title}"?',
                  style: AppTextStyles.bodyMedium),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(AppStrings.cancel,
                      style: AppTextStyles.labelLarge
                          .copyWith(color: AppColors.textSecondary)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(AppStrings.delete,
                      style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        );
      },
      onDismissed: (_) => _deleteMilestone(milestone.id),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline spine (RTL: placed on right side)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 0),
              child: Column(
                children: [
                  // Dot
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: dotColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: dotColor, width: 2),
                    ),
                    child: Center(
                      child: Text(icon,
                          style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                  // Line connecting to next
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: AppColors.borderLight,
                        margin:
                            const EdgeInsets.symmetric(vertical: 4),
                      ),
                    ),
                  if (isLast) const SizedBox(height: 16),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                    0, 0, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 8),
                    // Date + plant chip row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          milestone.formattedDate,
                          style: AppTextStyles.labelSmall,
                          textDirection: TextDirection.rtl,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: dotColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: dotColor.withOpacity(0.4)),
                          ),
                          child: Text(
                            milestone.plantName,
                            style: AppTextStyles.labelSmall.copyWith(
                                color: dotColor,
                                fontWeight: FontWeight.w600),
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Card body
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            milestone.title,
                            style: AppTextStyles.titleMedium,
                            textDirection: TextDirection.rtl,
                          ),
                          if (milestone.note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              milestone.note,
                              style: AppTextStyles.bodySmall,
                              textDirection: TextDirection.rtl,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          if (milestone.imagePath != null &&
                              milestone.imagePath!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(milestone.imagePath!),
                                height: 100,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMilestones() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.flag_outlined, size: 72, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              AppStrings.noMilestones,
              style:
                  AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddMilestoneSheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(AppStrings.addMilestone,
                  style: AppTextStyles.buttonText),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _milestoneColor(String type) {
    switch (type) {
      case 'leaf':
        return AppColors.primary;
      case 'flower':
        return Colors.pink;
      case 'repot':
        return AppColors.accent;
      case 'prune':
        return Colors.teal;
      case 'fertilize':
        return Colors.purple;
      default:
        return AppColors.info;
    }
  }

  String _milestoneIcon(String type) {
    switch (type) {
      case 'leaf':
        return '🌱';
      case 'flower':
        return '🌸';
      case 'repot':
        return '🪴';
      case 'prune':
        return '✂️';
      case 'fertilize':
        return '💊';
      default:
        return '⭐';
    }
  }
}

// ─── Stat Card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.headlineMedium.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }
}

// ─── Add Milestone Bottom Sheet ────────────────────────────────────────────────

class _AddMilestoneSheet extends StatefulWidget {
  final List<PlantIdentification> plants;
  final VoidCallback onSaved;

  const _AddMilestoneSheet({
    required this.plants,
    required this.onSaved,
  });

  @override
  State<_AddMilestoneSheet> createState() => _AddMilestoneSheetState();
}

class _AddMilestoneSheetState extends State<_AddMilestoneSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  PlantIdentification? _selectedPlant;
  String _selectedType = 'leaf';
  DateTime _selectedDate = DateTime.now();
  String? _imagePath;
  bool _isSaving = false;

  static const List<Map<String, String>> _types = [
    {'key': 'leaf', 'label': 'עלה ראשון', 'icon': '🌱'},
    {'key': 'flower', 'label': 'פרח ראשון', 'icon': '🌸'},
    {'key': 'repot', 'label': 'עציץ חדש', 'icon': '🪴'},
    {'key': 'prune', 'label': 'גיזום', 'icon': '✂️'},
    {'key': 'fertilize', 'label': 'דישון', 'icon': '💊'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.plants.isNotEmpty) {
      _selectedPlant = widget.plants.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: const Locale('he'),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null && mounted) {
      setState(() => _imagePath = picked.path);
    }
  }

  Future<void> _save() async {
    if (_selectedPlant == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('אנא בחר צמח',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ));
      return;
    }
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('אנא כתוב כותרת',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ));
      return;
    }

    setState(() => _isSaving = true);
    final milestone = ProgressMilestone(
      id: const Uuid().v4(),
      plantId: _selectedPlant!.id,
      plantName: _selectedPlant!.name,
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
      date: _selectedDate,
      imagePath: _imagePath,
      type: _selectedType,
    );
    await StorageService.saveMilestone(milestone);
    if (mounted) {
      Navigator.of(context).pop();
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('אבן הדרך נוספה!',
            textDirection: TextDirection.rtl,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsetsDirectional.fromSTEB(20, 20, 20, 20 + bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(AppStrings.addMilestone, style: AppTextStyles.headlineSmall),
              const SizedBox(height: 20),

              // Plant selector
              Text('בחר צמח',
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              widget.plants.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.inputBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Text(
                        'אין צמחים שזוהו עדיין. זהה צמח תחילה.',
                        style: AppTextStyles.hint,
                        textDirection: TextDirection.rtl,
                      ),
                    )
                  : DropdownButtonFormField<PlantIdentification>(
                      value: _selectedPlant,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        contentPadding:
                            const EdgeInsetsDirectional.symmetric(
                                horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.borderLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                      items: widget.plants
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(p.name,
                                    style: AppTextStyles.bodyMedium,
                                    textDirection: TextDirection.rtl),
                              ))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedPlant = v),
                    ),
              const SizedBox(height: 16),

              // Title field
              Text(AppStrings.milestoneTitle,
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'למשל: עלה ראשון צמח!',
                  hintStyle: AppTextStyles.hint,
                  hintTextDirection: TextDirection.rtl,
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  contentPadding:
                      const EdgeInsetsDirectional.symmetric(
                          horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Type selector
              Text('סוג אבן דרך',
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _types.map((t) {
                  final isSelected = _selectedType == t['key'];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedType = t['key']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.inputBackground,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t['icon']!,
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            t['label']!,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Note field
              Text(AppStrings.milestoneNote,
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'הערה אופציונלית...',
                  hintStyle: AppTextStyles.hint,
                  hintTextDirection: TextDirection.rtl,
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  contentPadding: const EdgeInsetsDirectional.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Date picker
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.inputBackground,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: AppTextStyles.bodyMedium,
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                      Text('שנה תאריך',
                          style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.primary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Photo picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.inputBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: _imagePath != null
                            ? AppColors.primary
                            : AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _imagePath != null
                            ? Icons.check_circle_rounded
                            : Icons.add_photo_alternate_rounded,
                        color: _imagePath != null
                            ? AppColors.success
                            : AppColors.textHint,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _imagePath != null
                              ? 'תמונה נבחרה'
                              : 'הוסף תמונה (אופציונלי)',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: _imagePath != null
                                ? AppColors.success
                                : AppColors.textHint,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                      if (_imagePath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(
                            File(_imagePath!),
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Save button
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(AppStrings.save,
                        style: AppTextStyles.buttonText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
