import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';

class RecommendedSuppliesScreen extends StatefulWidget {
  final PlantIdentification plant;
  final Map<String, dynamic>? routineData;

  const RecommendedSuppliesScreen({
    super.key,
    required this.plant,
    this.routineData,
  });

  @override
  State<RecommendedSuppliesScreen> createState() =>
      _RecommendedSuppliesScreenState();
}

class _RecommendedSuppliesScreenState
    extends State<RecommendedSuppliesScreen> {
  late List<_SupplyItem> _essentialSupplies;
  late List<_SupplyItem> _optionalSupplies;

  static const List<_SupplyItem> _defaultSupplies = [
    _SupplyItem(name: AppStrings.wateringCan, purpose: 'להשקות את הצמח בצורה מבוקרת', essential: true),
    _SupplyItem(name: AppStrings.sprayBottle, purpose: 'ריסוס עלים להגברת לחות', essential: true),
    _SupplyItem(name: AppStrings.fertilizer, purpose: 'תזונת הצמח ועידוד גדילה', essential: true),
    _SupplyItem(name: AppStrings.pot, purpose: 'בית מתאים לשורשי הצמח', essential: true),
    _SupplyItem(name: AppStrings.drainageSoil, purpose: 'אדמה מנקזת למניעת ריקבון שורשים', essential: true),
    _SupplyItem(name: AppStrings.pruningShears, purpose: 'קיצוץ עלים ורעפים מתים', essential: false),
    _SupplyItem(name: AppStrings.thermometer, purpose: 'מדידת טמפרטורת הסביבה', essential: false),
    _SupplyItem(name: AppStrings.growLight, purpose: 'תאורה מלאכותית לצמחי פנים', essential: false),
    _SupplyItem(name: AppStrings.humidifier, purpose: 'הגברת לחות אוויר לצמחים טרופיים', essential: false),
    _SupplyItem(name: AppStrings.pebbles, purpose: 'ניקוז מתחת לעציץ למניעת עומד מים', essential: false),
  ];

  @override
  void initState() {
    super.initState();
    _buildSupplies();
  }

  void _buildSupplies() {
    final raw = widget.routineData?['supplies'] as List?;
    List<_SupplyItem> all;
    if (raw != null && raw.isNotEmpty) {
      all = raw.cast<Map<String, dynamic>>().map((s) => _SupplyItem(
            name: s['name'] as String? ?? '',
            purpose: s['purpose'] as String? ?? '',
            essential: s['essential'] as bool? ?? false,
          )).toList();
    } else {
      all = _defaultSupplies;
    }
    _essentialSupplies = all.where((s) => s.essential).toList();
    _optionalSupplies = all.where((s) => !s.essential).toList();
  }

  IconData _supplyIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('ספריי') || lower.contains('ריסוס') || lower.contains('spray')) {
      return Icons.water_drop_outlined;
    }
    if (lower.contains('דשן') || lower.contains('דישון')) {
      return Icons.science_rounded;
    }
    if (lower.contains('מספריים') || lower.contains('גיזום')) {
      return Icons.content_cut_rounded;
    }
    if (lower.contains('עציץ')) {
      return Icons.local_florist_rounded;
    }
    if (lower.contains('אדמה') || lower.contains('סובסטרט') || lower.contains('חצץ')) {
      return Icons.grass_rounded;
    }
    if (lower.contains('נורה') || lower.contains('תאורה')) {
      return Icons.lightbulb_rounded;
    }
    if (lower.contains('מד חום') || lower.contains('thermometer') || lower.contains('טמפרטורה')) {
      return Icons.thermostat_rounded;
    }
    if (lower.contains('משקה') || lower.contains('מַשְׁקֶה') || lower.contains('השקיה') ||
        lower.contains('מזרם')) {
      return Icons.water_drop_rounded;
    }
    if (lower.contains('לחות') || lower.contains('humidifier')) {
      return Icons.air_rounded;
    }
    return Icons.spa_rounded;
  }

  Color _supplyIconColor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('ספריי') || lower.contains('השקיה') || lower.contains('משקה') ||
        lower.contains('מַשְׁקֶה')) {
      return const Color(0xFF1976D2);
    }
    if (lower.contains('דשן') || lower.contains('דישון')) {
      return const Color(0xFF7B1FA2);
    }
    if (lower.contains('מספריים')) return const Color(0xFF424242);
    if (lower.contains('עציץ')) return AppColors.primary;
    if (lower.contains('אדמה') || lower.contains('חצץ')) return const Color(0xFF795548);
    if (lower.contains('נורה')) return AppColors.accent;
    if (lower.contains('מד חום')) return const Color(0xFFE53935);
    return AppColors.secondary;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(AppStrings.recommendedSuppliesTitle,
              style: AppTextStyles.appBarTitle),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPlantHeader(),
                  const SizedBox(height: 24),
                  if (_essentialSupplies.isNotEmpty) ...[
                    _buildSectionHeader(
                      AppStrings.essentialSupplies,
                      Icons.star_rounded,
                      AppColors.accent,
                    ),
                    const SizedBox(height: 12),
                    ..._essentialSupplies.map((s) => _buildSupplyCard(s)),
                    const SizedBox(height: 20),
                  ],
                  if (_optionalSupplies.isNotEmpty) ...[
                    _buildSectionHeader(
                      AppStrings.optionalSupplies,
                      Icons.add_circle_outline_rounded,
                      AppColors.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    ..._optionalSupplies.map((s) => _buildSupplyCard(s)),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
            _buildFloatingSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantHeader() {
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsetsDirectional.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shopping_cart_rounded,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ציוד לטיפוח',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                ),
                Text(
                  widget.plant.name,
                  style: AppTextStyles.headlineMedium.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(title, style: AppTextStyles.sectionHeader),
      ],
    );
  }

  Widget _buildSupplyCard(_SupplyItem supply) {
    final iconColor = _supplyIconColor(supply.name);
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_supplyIcon(supply.name), color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(supply.name, style: AppTextStyles.titleMedium),
                const SizedBox(height: 3),
                Text(
                  supply.purpose,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildBadge(supply.essential),
        ],
      ),
    );
  }

  Widget _buildBadge(bool essential) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: essential
            ? AppColors.accent.withOpacity(0.12)
            : AppColors.textHint.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: essential
              ? AppColors.accent.withOpacity(0.5)
              : AppColors.textHint.withOpacity(0.3),
        ),
      ),
      child: Text(
        essential ? 'חיוני' : 'אופציונלי',
        style: AppTextStyles.labelSmall.copyWith(
          color: essential ? AppColors.accent : AppColors.textHint,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFloatingSummary() {
    return Positioned(
      bottom: 16,
      start: 16,
      end: 16,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.accent, size: 20),
            const SizedBox(width: 8),
            Text(
              '${_essentialSupplies.length} פריטים חיוניים',
              style: AppTextStyles.titleMedium.copyWith(color: Colors.white),
            ),
            const SizedBox(width: 16),
            Container(
              width: 1,
              height: 18,
              color: Colors.white.withOpacity(0.4),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.add_circle_outline_rounded,
                color: Colors.white70, size: 18),
            const SizedBox(width: 6),
            Text(
              '${_optionalSupplies.length} פריטים נוספים',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupplyItem {
  final String name;
  final String purpose;
  final bool essential;

  const _SupplyItem({
    required this.name,
    required this.purpose,
    required this.essential,
  });
}
