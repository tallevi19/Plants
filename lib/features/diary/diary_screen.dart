import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/diary_entry.dart';
import '../../core/models/plant_identification.dart';
import '../../core/services/storage_service.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  List<DiaryEntry> _entries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final entries = await StorageService.getDiaryEntries();
    if (mounted) {
      setState(() {
        _entries = entries;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteEntry(String id) async {
    await StorageService.deleteDiaryEntry(id);
    setState(() => _entries.removeWhere((e) => e.id == id));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.entryDeleted,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
            textDirection: TextDirection.rtl,
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Group entries into sections
  Map<String, List<DiaryEntry>> _groupEntries() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    final today = <DiaryEntry>[];
    final yesterday = <DiaryEntry>[];
    final thisWeek = <DiaryEntry>[];
    final older = <DiaryEntry>[];

    for (final entry in _entries) {
      if (entry.isToday) {
        today.add(entry);
      } else if (entry.isYesterday) {
        yesterday.add(entry);
      } else if (entry.date
          .isAfter(startOfWeek.subtract(const Duration(days: 1)))) {
        thisWeek.add(entry);
      } else {
        older.add(entry);
      }
    }

    final grouped = <String, List<DiaryEntry>>{};
    if (today.isNotEmpty) grouped['היום'] = today;
    if (yesterday.isNotEmpty) grouped['אתמול'] = yesterday;
    if (thisWeek.isNotEmpty) grouped['השבוע הזה'] = thisWeek;
    if (older.isNotEmpty) grouped['ישן יותר'] = older;
    return grouped;
  }

  void _showAddEntrySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEntrySheet(
        onSaved: () {
          _loadEntries();
        },
      ),
    );
  }

  void _showEntryDetail(DiaryEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EntryDetailSheet(entry: entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupEntries();
    final count = _entries.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.diaryTitle, style: AppTextStyles.appBarTitle),
            const SizedBox(width: 8),
            if (count > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count ${AppStrings.entriesCount}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        backgroundColor: AppColors.primary,
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEntrySheet,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : _entries.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadEntries,
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: _buildTodaysBanner()),
                      ..._buildGroupedSlivers(grouped),
                      const SliverToBoxAdapter(
                          child: SizedBox(height: 100)),
                    ],
                  ),
                ),
    );
  }

  Widget _buildTodaysBanner() {
    return GestureDetector(
      onTap: () => context.push('/todays-entries'),
      child: Container(
        margin: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.today_rounded, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.todaysEntries,
                style: AppTextStyles.titleMedium
                    .copyWith(color: Colors.white),
                textDirection: TextDirection.rtl,
              ),
            ),
            const Icon(Icons.chevron_left_rounded,
                color: Colors.white70, size: 22),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGroupedSlivers(Map<String, List<DiaryEntry>> grouped) {
    final slivers = <Widget>[];
    grouped.forEach((section, entries) {
      slivers.add(SliverToBoxAdapter(child: _buildSectionHeader(section)));
      slivers.add(SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildDismissibleEntry(entries[index]),
          childCount: entries.length,
        ),
      ));
    });
    return slivers;
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 6),
      child: Text(
        title,
        style: AppTextStyles.sectionHeader,
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildDismissibleEntry(DiaryEntry entry) {
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsetsDirectional.only(end: 20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_rounded, color: Colors.white, size: 26),
            SizedBox(height: 4),
            Text(
              'מחק',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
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
              title: Text('מחיקת רשומה', style: AppTextStyles.headlineSmall),
              content: Text(
                'האם למחוק את הרשומה?',
                style: AppTextStyles.bodyMedium,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(
                    AppStrings.cancel,
                    style: AppTextStyles.labelLarge
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(
                    AppStrings.delete,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      onDismissed: (_) => _deleteEntry(entry.id),
      child: _buildEntryCard(entry),
    );
  }

  Widget _buildEntryCard(DiaryEntry entry) {
    return GestureDetector(
      onTap: () => _showEntryDetail(entry),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 6,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image thumbnail
              if (entry.imagePath != null && entry.imagePath!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(entry.imagePath!),
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholderThumb(),
                  ),
                ),
              if (entry.imagePath != null && entry.imagePath!.isNotEmpty)
                const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Plant chip + time row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${entry.formattedDate} • ${entry.formattedTime}',
                          style: AppTextStyles.labelSmall,
                          textDirection: TextDirection.rtl,
                        ),
                        _buildPlantChip(entry.plantName),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Note preview
                    Text(
                      entry.note,
                      style: AppTextStyles.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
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

  Widget _placeholderThumb() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.image_rounded,
          color: AppColors.primary, size: 28),
    );
  }

  Widget _buildPlantChip(String plantName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.chipBorder),
      ),
      child: Text(
        plantName,
        style: AppTextStyles.chipText,
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_rounded,
                size: 80, color: AppColors.textHint),
            const SizedBox(height: 20),
            Text(
              AppStrings.diaryEmpty,
              style: AppTextStyles.bodyLarge
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddEntrySheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(AppStrings.addEntry,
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
}

// ─── Add Entry Bottom Sheet ────────────────────────────────────────────────────

class _AddEntrySheet extends StatefulWidget {
  final VoidCallback onSaved;

  const _AddEntrySheet({required this.onSaved});

  @override
  State<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<_AddEntrySheet> {
  final TextEditingController _noteController = TextEditingController();
  List<PlantIdentification> _plants = [];
  PlantIdentification? _selectedPlant;
  String? _imagePath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPlants();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadPlants() async {
    final plants = await StorageService.getIdentifications();
    if (mounted) {
      setState(() {
        _plants = plants;
        if (plants.isNotEmpty) _selectedPlant = plants.first;
      });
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('אנא בחר צמח',
              textDirection: TextDirection.rtl,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }
    if (_noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('אנא כתוב הערה',
              textDirection: TextDirection.rtl,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final entry = DiaryEntry(
      id: const Uuid().v4(),
      plantId: _selectedPlant!.id,
      plantName: _selectedPlant!.name,
      note: _noteController.text.trim(),
      date: DateTime.now(),
      imagePath: _imagePath,
    );
    await StorageService.saveDiaryEntry(entry);
    if (mounted) {
      Navigator.of(context).pop();
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.entryAdded,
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
              // Handle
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
              Text(AppStrings.newEntry, style: AppTextStyles.headlineSmall),
              const SizedBox(height: 20),

              // Plant selector
              Text(AppStrings.selectPlant,
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              _plants.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.inputBackground,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: AppColors.borderLight),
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
                        contentPadding: const EdgeInsetsDirectional
                            .symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.borderLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                      ),
                      items: _plants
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

              // Note field
              Text(AppStrings.noteContent,
                  style: AppTextStyles.titleSmall
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 4,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: AppStrings.writeNote,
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
                              : AppStrings.addPhoto,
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
                    : Text(AppStrings.save, style: AppTextStyles.buttonText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Entry Detail Bottom Sheet ─────────────────────────────────────────────────

class _EntryDetailSheet extends StatelessWidget {
  final DiaryEntry entry;

  const _EntryDetailSheet({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle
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
            // Header row: plant chip + date/time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${entry.formattedDate} • ${entry.formattedTime}',
                  style: AppTextStyles.labelMedium,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child: Text(entry.plantName,
                      style: AppTextStyles.chipText),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Image
            if (entry.imagePath != null && entry.imagePath!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(
                  File(entry.imagePath!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    color: AppColors.chipBackground,
                    child: const Center(
                      child: Icon(Icons.image_rounded,
                          color: AppColors.primary, size: 40),
                    ),
                  ),
                ),
              ),
            if (entry.imagePath != null && entry.imagePath!.isNotEmpty)
              const SizedBox(height: 16),
            // Note
            Text(entry.note,
                style: AppTextStyles.bodyLarge,
                textDirection: TextDirection.rtl),
            const SizedBox(height: 20),
            // Close button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.close,
                  style: AppTextStyles.labelLarge
                      .copyWith(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
