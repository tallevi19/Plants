import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../core/models/diary_entry.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/health_score_widget.dart';

class ResultsScreen extends StatelessWidget {
  final PlantIdentification plant;

  const ResultsScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _PlantImageSliverAppBar(plant: plant),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                _HealthScoreSection(plant: plant),
                const SizedBox(height: 20),
                _DescriptionSection(plant: plant),
                const SizedBox(height: 20),
                _ActionButtonsCard(plant: plant),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
                  child: _SaveToDiaryButton(plant: plant),
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sliver app bar with hero image ───────────────────────────────────────────

class _PlantImageSliverAppBar extends StatelessWidget {
  final PlantIdentification plant;

  const _PlantImageSliverAppBar({required this.plant});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      title: Text(
        AppStrings.identificationResult,
        style: AppTextStyles.appBarTitle,
      ),
      centerTitle: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Plant image or fallback gradient
            _buildImageArea(),

            // Semi-transparent gradient overlay at the bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 110,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.72),
                    ],
                  ),
                ),
              ),
            ),

            // Plant name + scientific name + confidence badge overlaid
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plant.name,
                                style: AppTextStyles.headlineMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  shadows: [
                                    const Shadow(
                                      color: Colors.black38,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (plant.scientificName.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  plant.scientificName,
                                  style: AppTextStyles.scientificName.copyWith(
                                    color: Colors.white70,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _ConfidenceBadge(confidence: plant.confidence),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageArea() {
    if (plant.imagePath.isNotEmpty) {
      final file = File(plant.imagePath);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 250,
        );
      }
    }

    // Fallback: gradient with leaf icon
    return Container(
      width: double.infinity,
      height: 250,
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: const Center(
        child: Icon(
          Icons.eco_rounded,
          size: 90,
          color: Colors.white54,
        ),
      ),
    );
  }
}

// ─── Confidence badge ──────────────────────────────────────────────────────────

class _ConfidenceBadge extends StatelessWidget {
  final double confidence;

  const _ConfidenceBadge({required this.confidence});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_rounded, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '${confidence.toInt()}%',
            style: AppTextStyles.labelMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Health score section ──────────────────────────────────────────────────────

class _HealthScoreSection extends StatelessWidget {
  final PlantIdentification plant;

  const _HealthScoreSection({required this.plant});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(AppStrings.healthScore, style: AppTextStyles.sectionHeader),
            const SizedBox(height: 20),
            HealthScoreCircle(score: plant.healthScore, size: 130),
            const SizedBox(height: 12),
            Text(
              plant.healthLabel,
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.healthColor(plant.healthScore),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Description section ───────────────────────────────────────────────────────

class _DescriptionSection extends StatelessWidget {
  final PlantIdentification plant;

  const _DescriptionSection({required this.plant});

  @override
  Widget build(BuildContext context) {
    if (plant.description.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(AppStrings.description, style: AppTextStyles.sectionHeader),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              plant.description,
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.start,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Four action buttons card ──────────────────────────────────────────────────

class _ActionButtonsCard extends StatelessWidget {
  final PlantIdentification plant;

  const _ActionButtonsCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _ActionButton(
              icon: Icons.info_rounded,
              label: AppStrings.plantDetails,
              color: AppColors.primary,
              onTap: () => context.push('/plant-details', extra: plant),
            ),
            _ActionButton(
              icon: Icons.favorite_rounded,
              label: AppStrings.healthInsights,
              color: AppColors.success,
              onTap: () => context.push('/health-insights', extra: plant),
            ),
            _ActionButton(
              icon: Icons.calendar_today_rounded,
              label: AppStrings.careRoutine,
              color: AppColors.accent,
              onTap: () => context.push('/care-routine', extra: plant),
            ),
            _ActionButton(
              icon: Icons.book_rounded,
              label: AppStrings.navDiary,
              color: AppColors.info,
              onTap: () => _showAddDiaryNoteDialog(context, plant),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Single action button (icon + label below) ─────────────────────────────────

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── "Save to diary" button ────────────────────────────────────────────────────

class _SaveToDiaryButton extends StatelessWidget {
  final PlantIdentification plant;

  const _SaveToDiaryButton({required this.plant});

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      text: AppStrings.saveToDiary,
      icon: Icons.book_rounded,
      colors: const [AppColors.success, AppColors.primaryLight],
      onPressed: () => _showAddDiaryNoteDialog(context, plant),
    );
  }
}

// ─── Shared diary dialog helper ────────────────────────────────────────────────

void _showAddDiaryNoteDialog(BuildContext context, PlantIdentification plant) {
  final controller = TextEditingController();

  showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.book_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(AppStrings.newEntry, style: AppTextStyles.headlineSmall),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plant.name,
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              minLines: 3,
              maxLines: 6,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: AppStrings.writeNote,
                hintStyle: AppTextStyles.hint,
              ),
              style: AppTextStyles.bodyMedium,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              AppStrings.cancel,
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final note = controller.text.trim();
              if (note.isEmpty) {
                Navigator.of(ctx).pop();
                return;
              }

              final entry = DiaryEntry(
                id: const Uuid().v4(),
                plantId: plant.id,
                plantName: plant.name,
                note: note,
                date: DateTime.now(),
                imagePath: plant.imagePath.isNotEmpty ? plant.imagePath : null,
              );

              await StorageService.saveDiaryEntry(entry);
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.entryAdded),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppStrings.save,
              style: AppTextStyles.buttonTextSmall,
            ),
          ),
        ],
      );
    },
  );
}
