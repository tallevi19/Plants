import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../core/services/gemini_service.dart';

class CareRoutineScreen extends StatefulWidget {
  final PlantIdentification plant;

  const CareRoutineScreen({super.key, required this.plant});

  @override
  State<CareRoutineScreen> createState() => _CareRoutineScreenState();
}

class _CareRoutineScreenState extends State<CareRoutineScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _routineData = {};
  String? _errorMessage;

  // ─── Mock data ────────────────────────────────────────────────────────────
  static Map<String, dynamic> _buildMockData(String plantName) => {
        'dailyRoutine': [
          {'task': 'בדוק לחות האדמה', 'time': 'בוקר', 'duration': '2 דקות', 'priority': 'high'},
          {'task': 'בדוק את מצב העלים', 'time': 'בוקר', 'duration': '3 דקות', 'priority': 'medium'},
          {'task': 'ודא חשיפה לאור מתאים', 'time': 'בוקר', 'duration': '1 דקה', 'priority': 'medium'},
          {'task': 'השקיה אם נדרש', 'time': 'צהריים', 'duration': '5 דקות', 'priority': 'high'},
          {'task': 'הסר עלים מתים', 'time': 'ערב', 'duration': '3 דקות', 'priority': 'low'},
          {'task': 'רשום ביומן', 'time': 'ערב', 'duration': '2 דקות', 'priority': 'low'},
        ],
        'weeklyRoutine': [
          {'day': 'ראשון', 'task': 'השקיה מעמיקה', 'duration': '10 דקות'},
          {'day': 'שלישי', 'task': 'בדיקת בריאות כללית', 'duration': '15 דקות'},
          {'day': 'חמישי', 'task': 'ניקוי העלים', 'duration': '10 דקות'},
          {'day': 'שישי', 'task': 'דישון שבועי', 'duration': '5 דקות'},
        ],
        'supplies': [
          {'name': 'מַשְׁקֶה', 'purpose': 'להשקות את הצמח', 'essential': true},
          {'name': 'ספריי', 'purpose': 'ריסוס עלים', 'essential': true},
          {'name': 'דשן', 'purpose': 'תזונת הצמח', 'essential': true},
          {'name': 'מספריים', 'purpose': 'קיצוץ עלים מתים', 'essential': false},
          {'name': 'מד חום', 'purpose': 'מדידת טמפרטורה', 'essential': false},
        ],
        'tips': [
          {
            'title': 'השקיה נכונה',
            'content': 'השקה רק כאשר האדמה יבשה לעומק 2-3 ס"מ. אל תשקה יתר על המידה.',
            'category': 'כללי',
          },
          {
            'title': 'אור מתאים',
            'content': 'הצב את $plantName ליד חלון עם אור עקיף בהיר. הימנע מאור שמש ישיר.',
            'category': 'כללי',
          },
          {
            'title': 'לחות אוויר',
            'content': 'שמור על לחות אוויר בינונית. רסס את העלים פעם ביומיים.',
            'category': 'כללי',
          },
        ],
        'seasonalAdvice': {
          'spring': 'האביב הוא עונת הגדילה – הגדל את כמות ההשקיה והדישון.',
          'summer': 'בקיץ הגן על הצמח מחום יתר ומאור שמש ישיר.',
          'autumn': 'בסתיו הפחת השקיה והכן את הצמח לשינה חורפית.',
          'winter': 'בחורף הפחת השקיה למינימום והרחק מקורות חום.',
        },
      };

  // ─── Lifecycle ────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadRoutineData();
  }

  Future<void> _loadRoutineData() async {
    if (!GeminiService.isConfigured) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) {
        setState(() {
          _routineData = _buildMockData(widget.plant.name);
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final data = await GeminiService.getCareRoutine(widget.plant.name);
      if (mounted) {
        setState(() {
          _routineData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _routineData = _buildMockData(widget.plant.name);
          _isLoading = false;
          _errorMessage = 'נטענו נתוני דוגמה';
        });
      }
    }
  }

  // ─── Navigation helpers ───────────────────────────────────────────────────
  void _navigateTo(String route) {
    context.push(route, extra: {
      'plant': widget.plant,
      'routineData': _routineData,
    });
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(AppStrings.personalizedCareRoutine,
              style: AppTextStyles.appBarTitle),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: _isLoading ? _buildLoading() : _buildContent(),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 24),
          Text('יוצר שגרת טיפוח מותאמת אישית...',
              style: AppTextStyles.bodyMedium),
          const SizedBox(height: 8),
          Text(widget.plant.name,
              style: AppTextStyles.titleLarge
                  .copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final tips = (_routineData['tips'] as List?)
            ?.take(3)
            .cast<Map<String, dynamic>>()
            .toList() ??
        [];

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_errorMessage != null) _buildInfoBanner(_errorMessage!),
          _buildHeaderCard(),
          const SizedBox(height: 24),
          Text('ניווט מהיר', style: AppTextStyles.sectionHeader),
          const SizedBox(height: 12),
          _buildNavGrid(),
          const SizedBox(height: 24),
          if (tips.isNotEmpty) ...[
            Text('טיפים מהירים', style: AppTextStyles.sectionHeader),
            const SizedBox(height: 12),
            ...tips.map((tip) => _buildQuickTipCard(tip)),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInfoBanner(String message) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.accent.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style:
                    AppTextStyles.bodySmall.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 36),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.plant.name,
                    style: AppTextStyles.headlineMedium
                        .copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text('שגרת טיפוח מותאמת אישית',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: Colors.white70)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(_routineData['dailyRoutine'] as List?)?.length ?? 0} משימות יומיות',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavGrid() {
    final cards = [
      _NavCardData(
        title: AppStrings.dailyRoutine,
        subtitle: 'משימות יומיות לטיפוח',
        icon: Icons.calendar_today_rounded,
        color: const Color(0xFF1976D2),
        route: '/daily-routine',
      ),
      _NavCardData(
        title: AppStrings.weeklyRoutine,
        subtitle: 'תכנית שבועית מסודרת',
        icon: Icons.date_range_rounded,
        color: const Color(0xFF7B1FA2),
        route: '/weekly-routine',
      ),
      _NavCardData(
        title: AppStrings.recommendedSupplies,
        subtitle: 'כל הציוד שתצטרך',
        icon: Icons.shopping_cart_rounded,
        color: const Color(0xFFE65100),
        route: '/recommended-supplies',
      ),
      _NavCardData(
        title: AppStrings.careTips,
        subtitle: 'עצות מקצועיות לצמח',
        icon: Icons.tips_and_updates_rounded,
        color: AppColors.primary,
        route: '/care-tips',
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.05,
      children: cards.map((card) => _buildNavCard(card)).toList(),
    );
  }

  Widget _buildNavCard(_NavCardData card) {
    return GestureDetector(
      onTap: () => _navigateTo(card.route),
      child: Container(
        padding: const EdgeInsetsDirectional.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.all(10),
                  decoration: BoxDecoration(
                    color: card.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(card.icon, color: card.color, size: 24),
                ),
                Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.textHint, size: 14),
              ],
            ),
            const Spacer(),
            Text(card.title,
                style: AppTextStyles.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(card.subtitle,
                style: AppTextStyles.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickTipCard(Map<String, dynamic> tip) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: BorderDirectional(
          start: BorderSide(color: AppColors.secondary, width: 3),
        ),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline_rounded,
              color: AppColors.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip['title'] as String? ?? '',
                    style: AppTextStyles.titleMedium),
                const SizedBox(height: 4),
                Text(tip['content'] as String? ?? '',
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  const _NavCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}
