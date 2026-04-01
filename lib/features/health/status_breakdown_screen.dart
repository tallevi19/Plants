import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../widgets/health_score_widget.dart';
import '../../widgets/section_header.dart';

// ── part data model ────────────────────────────────────────────────────────────

class _PartData {
  final String name;
  final double score;
  final IconData icon;
  final Color sectionColor;

  const _PartData({
    required this.name,
    required this.score,
    required this.icon,
    required this.sectionColor,
  });

  String get statusLabel {
    if (score >= 70) return 'בריא';
    if (score >= 40) return 'דורש תשומת לב';
    return 'לא בריא';
  }

  String get advice {
    if (score >= 70) {
      return 'מצב תקין. המשך לטפל בצמח כרגיל.';
    } else if (score >= 40) {
      return 'נדרש מעקב צמוד. שקול שיפור תנאי הגידול.';
    } else {
      return 'מצב קריטי. יש לטפל בבעיה בהקדם האפשרי.';
    }
  }

  Color get statusColor {
    if (score >= 70) return AppColors.healthExcellent;
    if (score >= 40) return AppColors.healthFair;
    return AppColors.healthPoor;
  }
}

// ── screen ─────────────────────────────────────────────────────────────────────

class StatusBreakdownScreen extends StatefulWidget {
  final PlantIdentification plant;

  const StatusBreakdownScreen({super.key, required this.plant});

  @override
  State<StatusBreakdownScreen> createState() => _StatusBreakdownScreenState();
}

class _StatusBreakdownScreenState extends State<StatusBreakdownScreen> {
  int _touchedIndex = -1;

  // ── part computation ─────────────────────────────────────────────────────────

  List<_PartData> _buildParts() {
    final s = widget.plant.healthScore;
    return [
      _PartData(
        name: 'עלים',
        score: (s - 5).clamp(0, 100),
        icon: Icons.eco_rounded,
        sectionColor: const Color(0xFF43A047),
      ),
      _PartData(
        name: 'גבעול',
        score: (s + 2).clamp(0, 100),
        icon: Icons.grass_rounded,
        sectionColor: const Color(0xFF66BB6A),
      ),
      _PartData(
        name: 'שורשים',
        score: (s - 3).clamp(0, 100),
        icon: Icons.account_tree_rounded,
        sectionColor: const Color(0xFF8D6E63),
      ),
      _PartData(
        name: 'אדמה',
        score: (s + 5).clamp(0, 100),
        icon: Icons.terrain_rounded,
        sectionColor: const Color(0xFFA1887F),
      ),
      _PartData(
        name: 'כולל',
        score: s.clamp(0, 100),
        icon: Icons.spa_rounded,
        sectionColor: AppColors.primary,
      ),
    ];
  }

  // ── build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final parts = _buildParts();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('פירוט מצב הצמח'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          end: 16,
          top: 20,
          bottom: 32,
        ),
        children: [
          _buildPieChartCard(parts),
          const SizedBox(height: 24),
          _buildLegend(parts),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'פירוט לפי חלק',
            icon: Icons.list_alt_rounded,
            iconColor: AppColors.primary,
          ),
          ...parts.map((p) => _buildPartCard(p)),
        ],
      ),
    );
  }

  // ── pie chart card ─────────────────────────────────────────────────────────────

  Widget _buildPieChartCard(List<_PartData> parts) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Text(
            widget.plant.name,
            style: AppTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'פירוט בריאות לפי איבר',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 60,
                    startDegreeOffset: -90,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            _touchedIndex = -1;
                            return;
                          }
                          _touchedIndex =
                              response.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    sections: List.generate(parts.length, (i) {
                      final part = parts[i];
                      final isTouched = i == _touchedIndex;
                      return PieChartSectionData(
                        value: part.score,
                        color: part.sectionColor
                            .withOpacity(isTouched ? 1.0 : 0.82),
                        radius: isTouched ? 52 : 44,
                        showTitle: false,
                        borderSide: isTouched
                            ? BorderSide(
                                color: part.sectionColor,
                                width: 2,
                              )
                            : BorderSide.none,
                      );
                    }),
                  ),
                ),
                // Center label
                _touchedIndex >= 0 && _touchedIndex < parts.length
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            parts[_touchedIndex].name,
                            style: AppTextStyles.labelMedium,
                          ),
                          Text(
                            '${parts[_touchedIndex].score.toInt()}%',
                            style: AppTextStyles.titleLarge.copyWith(
                              color: AppColors.healthColor(
                                  parts[_touchedIndex].score),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'בריאות',
                            style: AppTextStyles.labelMedium,
                          ),
                          Text(
                            '${widget.plant.healthScore.toInt()}%',
                            style: AppTextStyles.titleLarge.copyWith(
                              color: AppColors.healthColor(
                                  widget.plant.healthScore),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── legend ─────────────────────────────────────────────────────────────────────

  Widget _buildLegend(List<_PartData> parts) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        children: parts.map((p) => _legendItem(p)).toList(),
      ),
    );
  }

  Widget _legendItem(_PartData part) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: part.sectionColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${part.name} ${part.score.toInt()}%',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ── part detail card ───────────────────────────────────────────────────────────

  Widget _buildPartCard(_PartData part) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
        border: Border.all(
          color: part.statusColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: icon + name + status chip
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: part.sectionColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(part.icon, color: part.sectionColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  part.name,
                  style: AppTextStyles.titleLarge,
                ),
              ),
              _statusChip(part),
            ],
          ),
          const SizedBox(height: 14),
          // Score bar
          HealthScoreBar(
            label: '${part.score.toInt()}% בריאות',
            score: part.score,
            height: 10,
          ),
          const SizedBox(height: 12),
          // Advice text
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: part.statusColor.withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  part.score >= 70
                      ? Icons.check_circle_outline_rounded
                      : part.score >= 40
                          ? Icons.info_outline_rounded
                          : Icons.error_outline_rounded,
                  color: part.statusColor,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    part.advice,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(_PartData part) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: part.statusColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: part.statusColor.withOpacity(0.35)),
      ),
      child: Text(
        part.statusLabel,
        style: AppTextStyles.labelSmall.copyWith(
          color: part.statusColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
