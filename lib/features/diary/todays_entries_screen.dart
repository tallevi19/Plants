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

class TodaysEntriesScreen extends StatefulWidget {
  const TodaysEntriesScreen({super.key});

  @override
  State<TodaysEntriesScreen> createState() => _TodaysEntriesScreenState();
}

class _TodaysEntriesScreenState extends State<TodaysEntriesScreen> {
  List<DiaryEntry> _entries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final entries = await StorageService.getTodaysEntries();
    if (mounted) {
      setState(() {
        _entries = entries;
        _isLoading = false;
      });
    }
  }

  void _showAddEntrySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEntrySheet(
        onSaved: _loadEntries,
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(AppStrings.todaysEntries, style: AppTextStyles.appBarTitle),
          backgroundColor: AppColors.primary,
          centerTitle: true,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddEntrySheet,
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add_rounded, color: Colors.white),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadEntries,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildSummaryCard(),
                    ),
                    if (_entries.isEmpty)
                      SliverFillRemaining(
                        child: _buildEmptyState(),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _buildEntryCard(_entries[index]),
                          childCount: _entries.length,
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'הוספת ${_entries.length} רשומות היום',
              style: AppTextStyles.titleMedium.copyWith(color: Colors.white),
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(DiaryEntry entry) {
    return GestureDetector(
      onTap: () => _showEntryDetail(entry),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image (if present)
            if (entry.imagePath != null && entry.imagePath!.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16)),
                child: Image.file(
                  File(entry.imagePath!),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 140,
                    color: AppColors.chipBackground,
                    child: const Center(
                      child: Icon(Icons.image_rounded,
                          color: AppColors.primary, size: 40),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Top row: time + plant chip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 14, color: AppColors.textHint),
                          const SizedBox(width: 4),
                          Text(
                            entry.formattedTime,
                            style: AppTextStyles.labelSmall,
                          ),
                        ],
                      ),
                      _buildPlantChip(entry.plantName),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Note
                  Text(
                    entry.note,
                    style: AppTextStyles.bodyMedium,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
            const Icon(Icons.wb_sunny_outlined,
                size: 72, color: AppColors.textHint),
            const SizedBox(height: 20),
            Text(
              'לא נוספו רשומות היום עדיין',
              style: AppTextStyles.bodyLarge
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddEntrySheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(AppStrings.addEntry, style: AppTextStyles.buttonText),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${entry.formattedDate} • ${entry.formattedTime}',
                  style: AppTextStyles.labelMedium,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child:
                      Text(entry.plantName, style: AppTextStyles.chipText),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
            Text(entry.note,
                style: AppTextStyles.bodyLarge,
                textDirection: TextDirection.rtl),
            const SizedBox(height: 20),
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
