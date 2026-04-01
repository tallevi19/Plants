import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';

class HealthScoreCircle extends StatelessWidget {
  final double score;
  final double size;
  final double strokeWidth;

  const HealthScoreCircle({
    super.key,
    required this.score,
    this.size = 120,
    this.strokeWidth = 10,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(score);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: strokeWidth,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score.toInt().toString(),
                style: AppTextStyles.healthScore.copyWith(color: color),
              ),
              Text(
                '%',
                style: AppTextStyles.bodySmall.copyWith(color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HealthScoreBadge extends StatelessWidget {
  final double score;

  const HealthScoreBadge({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(score);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite_rounded, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '${score.toInt()}%',
            style: AppTextStyles.labelSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class HealthScoreChip extends StatelessWidget {
  final double score;

  const HealthScoreChip({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(score);
    String label;
    if (score >= 80) label = 'מצוין';
    else if (score >= 60) label = 'טוב';
    else if (score >= 40) label = 'סביר';
    else if (score >= 20) label = 'גרוע';
    else label = 'קריטי';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class HealthScoreBar extends StatelessWidget {
  final String label;
  final double score;
  final double height;

  const HealthScoreBar({
    super.key,
    required this.label,
    required this.score,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(score);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: AppTextStyles.bodySmall),
            ),
            Text(
              '${score.toInt()}%',
              style: AppTextStyles.labelMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: score / 100,
            minHeight: height,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
