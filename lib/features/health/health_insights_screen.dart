import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/health_score_widget.dart';
import '../../widgets/section_header.dart';

class HealthInsightsScreen extends StatelessWidget {
  final PlantIdentification plant;

  const HealthInsightsScreen({super.key, required this.plant});

  // ── helpers ──────────────────────────────────────────────────────────────

  String _healthLabel(double score) {
    if (score >= 80) return 'מצוין';
    if (score >= 60) return 'טוב';
    if (score >= 40) return 'סביר';
    if (score >= 20) return 'גרוע';
    return 'קריטי';
  }

  double _clamp(double v) => v.clamp(0.0, 100.0);

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final scoreColor = AppColors.healthColor(plant.healthScore);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('תובנות בריאות'),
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
          _buildScoreCard(scoreColor),
          const SizedBox(height: 24),
          _buildHealthMetricsSection(),
          const SizedBox(height: 24),
          _buildIssuesSection(),
          const SizedBox(height: 24),
          _buildRecommendationsSection(),
          const SizedBox(height: 32),
          _buildBottomButtons(context),
        ],
      ),
    );
  }

  // ── top score card ────────────────────────────────────────────────────────

  Widget _buildScoreCard(Color scoreColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          HealthScoreCircle(score: plant.healthScore, size: 140, strokeWidth: 12),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: scoreColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: scoreColor.withOpacity(0.35)),
            ),
            child: Text(
              _healthLabel(plant.healthScore),
              style: AppTextStyles.titleLarge.copyWith(
                color: scoreColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            plant.name,
            style: AppTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          if (plant.scientificName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              plant.scientificName,
              style: AppTextStyles.scientificName,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  // ── health metrics section ────────────────────────────────────────────────

  Widget _buildHealthMetricsSection() {
    final metrics = [
      _MetricItem(label: 'עלים', score: _clamp(plant.healthScore - 5)),
      _MetricItem(label: 'גבעול', score: _clamp(plant.healthScore + 2)),
      _MetricItem(label: 'שורשים', score: _clamp(plant.healthScore - 3)),
      _MetricItem(label: 'אדמה', score: _clamp(plant.healthScore + 5)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'מדדים בריאותיים',
          icon: Icons.monitor_heart_rounded,
          iconColor: AppColors.primary,
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            children: [
              for (int i = 0; i < metrics.length; i++) ...[
                HealthScoreBar(
                  label: metrics[i].label,
                  score: metrics[i].score,
                  height: 10,
                ),
                if (i < metrics.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── issues section ────────────────────────────────────────────────────────

  Widget _buildIssuesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'בעיות שנמצאו',
          icon: Icons.search_rounded,
          iconColor: AppColors.accent,
        ),
        if (plant.healthIssues.isEmpty)
          _buildNoIssuesCard()
        else
          Column(
            children: plant.healthIssues
                .map((issue) => _buildIssueCard(issue))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildNoIssuesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.healthExcellent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.healthExcellent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.healthExcellent.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.healthExcellent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'לא נמצאו בעיות! הצמח שלך בריא 🌿',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.healthExcellent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssueCard(String issue) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsetsDirectional.only(end: 12),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.accent,
              size: 18,
            ),
          ),
          Expanded(
            child: Text(
              issue,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── recommendations section ───────────────────────────────────────────────

  Widget _buildRecommendationsSection() {
    if (plant.recommendations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'המלצות',
          icon: Icons.tips_and_updates_rounded,
          iconColor: AppColors.primary,
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            children: [
              for (int i = 0; i < plant.recommendations.length; i++) ...[
                _buildRecommendationItem(plant.recommendations[i]),
                if (i < plant.recommendations.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Divider(
                      height: 1,
                      color: AppColors.divider,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsetsDirectional.only(end: 12),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(4),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
        ),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }

  // ── bottom action buttons ─────────────────────────────────────────────────

  Widget _buildBottomButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlineGradientButton(
            text: 'מגמת בריאות',
            icon: Icons.show_chart_rounded,
            height: 52,
            onPressed: () => context.push('/health-trend', extra: plant),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GradientButton(
            text: 'פירוט מצב',
            icon: Icons.pie_chart_rounded,
            height: 52,
            onPressed: () => context.push('/status-breakdown', extra: plant),
          ),
        ),
      ],
    );
  }
}

// ── local data class ──────────────────────────────────────────────────────────

class _MetricItem {
  final String label;
  final double score;
  const _MetricItem({required this.label, required this.score});
}
