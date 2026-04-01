import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../widgets/section_header.dart';
import '../../widgets/info_row.dart';

class PlantCharacteristicsScreen extends StatefulWidget {
  final PlantIdentification plant;

  const PlantCharacteristicsScreen({super.key, required this.plant});

  @override
  State<PlantCharacteristicsScreen> createState() =>
      _PlantCharacteristicsScreenState();
}

class _PlantCharacteristicsScreenState
    extends State<PlantCharacteristicsScreen> {
  // Tracks which care-tip indices have been marked as read
  late final List<bool> _tipRead;

  @override
  void initState() {
    super.initState();
    _tipRead =
        List<bool>.filled(widget.plant.careTips.length, false);
  }

  void _toggleTip(int index) {
    setState(() => _tipRead[index] = !_tipRead[index]);
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('מאפיינים וטיפים'),
        backgroundColor: AppColors.primary,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 0,
          end: 0,
          top: 20,
          bottom: 32,
        ),
        children: [
          // ── Section 1: Plant characteristics grid ──────────────────────────
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 0, end: 0),
            child: SectionHeader(
              title: 'מאפייני הצמח',
              icon: Icons.info_outline_rounded,
              iconColor: AppColors.primary,
            ),
          ),
          _buildCharacteristicsGrid(plant),
          const SizedBox(height: 24),

          // ── Section 2: Care tips ──────────────────────────────────────────
          if (plant.careTips.isNotEmpty) ...[
            SectionHeader(
              title: AppStrings.careTips,
              icon: Icons.tips_and_updates_rounded,
              iconColor: AppColors.success,
            ),
            _buildCareTipsList(plant),
            const SizedBox(height: 24),
          ],

          // ── Section 3: Known issues ───────────────────────────────────────
          if (plant.healthIssues.isNotEmpty) ...[
            SectionHeader(
              title: 'בעיות ידועות',
              icon: Icons.warning_amber_rounded,
              iconColor: AppColors.warning,
            ),
            _buildHealthIssuesList(plant),
            const SizedBox(height: 24),
          ],

          // ── Section 4: Recommendations ────────────────────────────────────
          if (plant.recommendations.isNotEmpty) ...[
            SectionHeader(
              title: AppStrings.recommendations,
              icon: Icons.lightbulb_rounded,
              iconColor: AppColors.accentLight,
            ),
            _buildRecommendations(plant),
          ],
        ],
      ),
    );
  }

  // ── characteristics grid ───────────────────────────────────────────────────

  Widget _buildCharacteristicsGrid(PlantIdentification plant) {
    final characteristics = <_CharacteristicItem>[
      _CharacteristicItem(
        icon: Icons.wb_sunny_rounded,
        label: 'אור שמש',
        value: plant.sunlight,
        color: AppColors.accentLight,
      ),
      _CharacteristicItem(
        icon: Icons.water_drop_rounded,
        label: 'השקיה',
        value: plant.wateringFrequency,
        color: AppColors.info,
      ),
      _CharacteristicItem(
        icon: Icons.water_rounded,
        label: 'לחות',
        value: plant.humidity,
        color: Color(0xFF29B6F6),
      ),
      _CharacteristicItem(
        icon: Icons.thermostat_rounded,
        label: 'טמפרטורה',
        value: plant.temperature,
        color: AppColors.error,
      ),
      _CharacteristicItem(
        icon: Icons.grass_rounded,
        label: 'אדמה',
        value: plant.soilType,
        color: AppColors.primaryDark,
      ),
      _CharacteristicItem(
        icon: Icons.trending_up_rounded,
        label: 'גידול',
        value: plant.growthRate,
        color: AppColors.success,
      ),
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
        ),
        itemCount: characteristics.length,
        itemBuilder: (context, index) =>
            _buildCharacteristicCard(characteristics[index]),
      ),
    );
  }

  Widget _buildCharacteristicCard(_CharacteristicItem item) {
    return Container(
      padding: const EdgeInsets.all(14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: item.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(item.icon, size: 17, color: item.color),
          ),
          const SizedBox(height: 7),
          Text(
            item.label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.value.isEmpty ? '-' : item.value,
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── care tips list with tap-to-read ───────────────────────────────────────

  Widget _buildCareTipsList(PlantIdentification plant) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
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
        child: Column(
          children: plant.careTips.asMap().entries.map((entry) {
            final index = entry.key;
            final tip = entry.value;
            final isRead = _tipRead[index];
            final isLast = index == plant.careTips.length - 1;

            return Column(
              children: [
                InkWell(
                  onTap: () => _toggleTip(index),
                  borderRadius: BorderRadius.vertical(
                    top: index == 0
                        ? const Radius.circular(16)
                        : Radius.zero,
                    bottom: isLast
                        ? const Radius.circular(16)
                        : Radius.zero,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 14,
                      top: 12,
                      bottom: 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tip text (RTL: starts on the right)
                        Expanded(
                          child: Text(
                            tip,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: isRead
                                  ? AppColors.textHint
                                  : AppColors.textPrimary,
                              decoration: isRead
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Green checkbox circle on the right (start in RTL)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isRead
                                ? AppColors.success
                                : Colors.transparent,
                            border: Border.all(
                              color: isRead
                                  ? AppColors.success
                                  : AppColors.border,
                              width: 2,
                            ),
                          ),
                          child: isRead
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 16)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isLast)
                  const Divider(height: 1, indent: 16, endIndent: 16),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── health issues ─────────────────────────────────────────────────────────

  Widget _buildHealthIssuesList(PlantIdentification plant) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
      child: Column(
        children: plant.healthIssues.map((issue) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsetsDirectional.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.warning.withOpacity(0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text (RTL: right side)
                Expanded(
                  child: Text(
                    issue,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
                const SizedBox(width: 12),
                // Warning icon (left side in RTL)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.warning,
                    size: 18,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── recommendations ───────────────────────────────────────────────────────

  Widget _buildRecommendations(PlantIdentification plant) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        textDirection: TextDirection.rtl,
        children: plant.recommendations
            .map((rec) => _RecommendationChip(text: rec))
            .toList(),
      ),
    );
  }
}

// ── recommendation chip ────────────────────────────────────────────────────────

class _RecommendationChip extends StatelessWidget {
  final String text;

  const _RecommendationChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(
        start: 14,
        end: 10,
        top: 8,
        bottom: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: AppTextStyles.chipText.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              size: 11,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── local data classes ─────────────────────────────────────────────────────────

class _CharacteristicItem {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _CharacteristicItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}
