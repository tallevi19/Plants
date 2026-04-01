import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../widgets/section_header.dart';

// ── period enum ───────────────────────────────────────────────────────────────

enum _Period { week, month, threeMonths }

extension _PeriodLabel on _Period {
  String get label {
    switch (this) {
      case _Period.week:
        return 'שבוע';
      case _Period.month:
        return 'חודש';
      case _Period.threeMonths:
        return '3 חודשים';
    }
  }

  int get days {
    switch (this) {
      case _Period.week:
        return 7;
      case _Period.month:
        return 30;
      case _Period.threeMonths:
        return 90;
    }
  }
}

// ── screen ────────────────────────────────────────────────────────────────────

class HealthScoreTrendScreen extends StatefulWidget {
  final PlantIdentification plant;

  const HealthScoreTrendScreen({super.key, required this.plant});

  @override
  State<HealthScoreTrendScreen> createState() => _HealthScoreTrendScreenState();
}

class _HealthScoreTrendScreenState extends State<HealthScoreTrendScreen> {
  _Period _selectedPeriod = _Period.week;

  // ── data generation ─────────────────────────────────────────────────────────

  /// Returns a list of (day-offset, score) pairs for the selected period.
  /// If plant.healthHistory has enough data it is used directly; otherwise
  /// mock values are generated around plant.healthScore ± 10.
  List<({int day, double score})> _buildDataPoints() {
    final days = _selectedPeriod.days;
    final history = widget.plant.healthHistory;

    if (history.isNotEmpty) {
      // Use real history data; take the last [days] points (or pad with mock)
      final usable = history.length >= days
          ? history.sublist(history.length - days)
          : history;

      return List.generate(days, (i) {
        final idx = i - (days - usable.length);
        double score;
        if (idx < 0) {
          // pad beginning with synthetic values
          final rng = Random(widget.plant.id.hashCode + i);
          score = (widget.plant.healthScore + (rng.nextDouble() - 0.5) * 20)
              .clamp(0, 100);
        } else {
          score = usable[idx];
        }
        return (day: i, score: score);
      });
    }

    // Fully synthetic data
    final rng = Random(widget.plant.id.hashCode);
    double base = widget.plant.healthScore;
    return List.generate(days, (i) {
      base = (base + (rng.nextDouble() - 0.45) * 8).clamp(0, 100);
      return (day: i, score: base);
    });
  }

  // ── label helpers ────────────────────────────────────────────────────────────

  String _dayLabel(int dayOffset) {
    final date = DateTime.now().subtract(
      Duration(days: _selectedPeriod.days - 1 - dayOffset),
    );
    switch (_selectedPeriod) {
      case _Period.week:
        const weekdays = ['א', 'ב', 'ג', 'ד', 'ה', 'ו', 'ש'];
        return weekdays[date.weekday % 7];
      case _Period.month:
        return '${date.day}/${date.month}';
      case _Period.threeMonths:
        return '${date.day}/${date.month}';
    }
  }

  String _fullDateLabel(int dayOffset) {
    final date = DateTime.now().subtract(
      Duration(days: _selectedPeriod.days - 1 - dayOffset),
    );
    return '${date.day}/${date.month}/${date.year}';
  }

  // ── trend determination ──────────────────────────────────────────────────────

  ({String label, IconData icon, Color color}) _trendInfo(
      List<({int day, double score})> points) {
    if (points.length < 2) {
      return (label: 'יציב', icon: Icons.trending_flat_rounded, color: AppColors.healthGood);
    }
    final first = points.first.score;
    final last = points.last.score;
    final delta = last - first;
    if (delta > 5) {
      return (
        label: 'עולה',
        icon: Icons.trending_up_rounded,
        color: AppColors.healthExcellent,
      );
    } else if (delta < -5) {
      return (
        label: 'יורד',
        icon: Icons.trending_down_rounded,
        color: AppColors.healthPoor,
      );
    }
    return (label: 'יציב', icon: Icons.trending_flat_rounded, color: AppColors.healthGood);
  }

  // ── build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final points = _buildDataPoints();
    final avg = points.map((p) => p.score).reduce((a, b) => a + b) / points.length;
    final maxScore = points.map((p) => p.score).reduce(max);
    final minScore = points.map((p) => p.score).reduce(min);
    final trend = _trendInfo(points);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('מגמת בריאות'),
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
          _buildPeriodToggle(),
          const SizedBox(height: 20),
          _buildChartCard(points),
          const SizedBox(height: 24),
          _buildStatsRow(avg, maxScore, minScore, trend),
          const SizedBox(height: 24),
          _buildHistorySection(points),
        ],
      ),
    );
  }

  // ── period toggle ─────────────────────────────────────────────────────────────

  Widget _buildPeriodToggle() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: _Period.values
            .map((p) => Expanded(child: _periodButton(p)))
            .toList(),
      ),
    );
  }

  Widget _periodButton(_Period period) {
    final selected = _selectedPeriod == period;
    return GestureDetector(
      onTap: () => setState(() => _selectedPeriod = period),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          period.label,
          style: AppTextStyles.labelLarge.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ── chart card ────────────────────────────────────────────────────────────────

  Widget _buildChartCard(List<({int day, double score})> points) {
    // For large periods reduce label density
    final step = _selectedPeriod == _Period.week
        ? 1
        : _selectedPeriod == _Period.month
            ? 5
            : 15;

    final spots = points
        .map((p) => FlSpot(p.day.toDouble(), p.score))
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: SizedBox(
        height: 220,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: 100,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 25,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppColors.divider,
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 25,
                  reservedSize: 32,
                  getTitlesWidget: (value, meta) => Text(
                    value.toInt().toString(),
                    style: AppTextStyles.labelSmall,
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: step.toDouble(),
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx % step != 0) return const SizedBox.shrink();
                    if (idx < 0 || idx >= points.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _dayLabel(idx),
                        style: AppTextStyles.labelSmall,
                      ),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.35,
                color: AppColors.primary,
                barWidth: 2.5,
                dotData: FlDotData(
                  show: spots.length <= 7,
                  getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                    radius: 4,
                    color: AppColors.cardBackground,
                    strokeWidth: 2,
                    strokeColor: AppColors.primary,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.25),
                      AppColors.primary.withOpacity(0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColors.primary,
                getTooltipItems: (spots) => spots
                    .map(
                      (s) => LineTooltipItem(
                        '${s.y.toInt()}%',
                        AppTextStyles.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── stats row ─────────────────────────────────────────────────────────────────

  Widget _buildStatsRow(
    double avg,
    double maxScore,
    double minScore,
    ({String label, IconData icon, Color color}) trend,
  ) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            title: 'ממוצע',
            value: '${avg.toInt()}%',
            icon: Icons.equalizer_rounded,
            color: AppColors.healthColor(avg),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            title: 'גבוה ביותר',
            value: '${maxScore.toInt()}%',
            icon: Icons.arrow_upward_rounded,
            color: AppColors.healthExcellent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            title: 'נמוך ביותר',
            value: '${minScore.toInt()}%',
            icon: Icons.arrow_downward_rounded,
            color: AppColors.healthColor(minScore),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            title: 'מגמה',
            value: trend.label,
            icon: trend.icon,
            color: trend.color,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: AppTextStyles.labelSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── history section ───────────────────────────────────────────────────────────

  Widget _buildHistorySection(List<({int day, double score})> points) {
    // Show most recent entries first, max 15 rows to keep the list manageable
    final display = points.reversed.take(15).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'היסטוריה',
          icon: Icons.history_rounded,
          iconColor: AppColors.primary,
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            children: [
              for (int i = 0; i < display.length; i++) ...[
                _historyRow(display[i].day, display[i].score),
                if (i < display.length - 1)
                  const Divider(height: 1, indent: 16, endIndent: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _historyRow(int dayOffset, double score) {
    final color = AppColors.healthColor(score);
    String label;
    if (score >= 80) {
      label = 'מצוין';
    } else if (score >= 60) {
      label = 'טוב';
    } else if (score >= 40) {
      label = 'סביר';
    } else if (score >= 20) {
      label = 'גרוע';
    } else {
      label = 'קריטי';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _fullDateLabel(dayOffset),
              style: AppTextStyles.bodyMedium,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${score.toInt()}%',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
