import 'dart:io';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/models/plant_identification.dart';
import 'health_score_widget.dart';

class PlantCard extends StatelessWidget {
  final PlantIdentification plant;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool showHealthScore;
  final bool compact;

  const PlantCard({
    super.key,
    required this.plant,
    this.onTap,
    this.onDelete,
    this.showHealthScore = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: compact ? _buildCompact() : _buildFull(),
      ),
    );
  }

  Widget _buildFull() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image
        Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: _buildImage(height: 160),
            ),
            if (showHealthScore)
              PositionedDirectional(
                top: 10,
                end: 10,
                child: HealthScoreBadge(score: plant.healthScore),
              ),
            if (onDelete != null)
              PositionedDirectional(
                top: 10,
                start: 10,
                child: GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
          ],
        ),
        // Info
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(plant.name, style: AppTextStyles.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              if (plant.scientificName.isNotEmpty)
                Text(plant.scientificName, style: AppTextStyles.scientificName, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 13, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Text(plant.formattedDate, style: AppTextStyles.labelSmall),
                  const Spacer(),
                  const Icon(Icons.chevron_left_rounded, size: 18, color: AppColors.textHint),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompact() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
          child: _buildImage(width: 80, height: 80),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 8, top: 10, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plant.name, style: AppTextStyles.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (plant.scientificName.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(plant.scientificName, style: AppTextStyles.scientificName, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (showHealthScore) HealthScoreChip(score: plant.healthScore),
                    const Spacer(),
                    Text(plant.formattedDate, style: AppTextStyles.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsetsDirectional.only(end: 8),
          child: Icon(Icons.chevron_left_rounded, color: AppColors.textHint),
        ),
      ],
    );
  }

  Widget _buildImage({double? width, double? height}) {
    if (plant.imagePath.isEmpty) {
      return Container(
        width: width,
        height: height ?? 160,
        color: AppColors.secondaryLight.withOpacity(0.3),
        child: const Icon(Icons.local_florist_rounded, size: 48, color: AppColors.primary),
      );
    }

    final file = File(plant.imagePath);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: width,
        height: height ?? 160,
        fit: BoxFit.cover,
      );
    }

    return Container(
      width: width,
      height: height ?? 160,
      color: AppColors.secondaryLight.withOpacity(0.3),
      child: const Icon(Icons.local_florist_rounded, size: 48, color: AppColors.primary),
    );
  }
}
