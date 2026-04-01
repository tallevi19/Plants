import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';

class CareTipsScreen extends StatefulWidget {
  final PlantIdentification plant;
  final Map<String, dynamic>? routineData;

  const CareTipsScreen({
    super.key,
    required this.plant,
    this.routineData,
  });

  @override
  State<CareTipsScreen> createState() => _CareTipsScreenState();
}

class _CareTipsScreenState extends State<CareTipsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late List<_TipItem> _generalTips;
  late Map<String, String> _seasonalAdvice;

  static const List<_TroubleshootingItem> _troubleshootingItems = [
    _TroubleshootingItem(
      title: 'צהבת עלים',
      icon: Icons.warning_amber_rounded,
      color: Color(0xFFF9A825),
      symptoms: 'עלים הופכים צהובים, לעיתים מתחילים מהשוליים ומתפשטים פנימה.',
      causes: 'השקיה עודפת, מחסור בחנקן, חשיפה לשמש חזקה מדי, או pH אדמה לא מאוזן.',
      solutions: 'הפחת השקיה, הוסף דשן עשיר בחנקן, הרחק מאור שמש ישיר, ובדוק את pH האדמה.',
    ),
    _TroubleshootingItem(
      title: 'נשירת עלים',
      icon: Icons.eco_outlined,
      color: Color(0xFF795548),
      symptoms: 'עלים נושרים בצורה מוגברת, גם בריאים וגם עם צבע תקין.',
      causes: 'שינוי פתאומי בסביבה, טמפרטורה קיצונית, רוח יבשה, או חוסר אור.',
      solutions: 'אל תזיז את הצמח, שמור על טמפרטורה יציבה, הרחק מפתחים ומזגנים, הוסף תאורה.',
    ),
    _TroubleshootingItem(
      title: 'שורשים רקובים',
      icon: Icons.healing_rounded,
      color: Color(0xFFD32F2F),
      symptoms: 'הצמח נבול למרות השקיה, עלים נושרים, ריח רע מהאדמה, שורשים שחורים/חומים ורכים.',
      causes: 'השקיה יתרה, ניקוז לקוי, אדמה שאינה מנקזת.',
      solutions: 'הוצא את הצמח מהעציץ, קצץ שורשים רקובים, טפל בפטרייה, שתול באדמה טרייה מנקזת.',
    ),
    _TroubleshootingItem(
      title: 'מזיקים',
      icon: Icons.bug_report_rounded,
      color: Color(0xFF6D4C41),
      symptoms: 'כתמים לבנים/חומים על עלים, חוטי קורי עכביש, עלים דביקים, פגיעות ניכרות.',
      causes: 'כינים, קרדיות עכבישים, מזחלות, או זבובי אדמה.',
      solutions: 'ריסוס בתמיסת סבון-מים, שמן נים, או חומר הדברה מתאים. הסר עלים נגועים קשות.',
    ),
  ];

  static const List<_TipItem> _defaultGeneralTips = [
    _TipItem(
      title: 'השקיה נכונה',
      content: 'השקה רק כאשר האדמה יבשה לעומק 2–3 ס"מ. עדיף להשקות עמוק ולעיתים רחוקות מאשר מעט כל יום.',
      category: 'כללי',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF1976D2),
    ),
    _TipItem(
      title: 'אור מתאים',
      content: 'הצב ליד חלון עם אור עקיף בהיר. הימנע מאור שמש ישיר שעלול לשרוף את העלים.',
      category: 'כללי',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFFF9A825),
    ),
    _TipItem(
      title: 'לחות אוויר',
      content: 'שמור על לחות אוויר בינונית. רסס את העלים פעם ביומיים, או השתמש במכשיר לחות.',
      category: 'כללי',
      icon: Icons.air_rounded,
      color: Color(0xFF26C6DA),
    ),
    _TipItem(
      title: 'דישון',
      content: 'דשן פעם בחודש בעונת הגדילה (אביב-קיץ). הפחת דישון בחורף כאשר הצמח במנוחה.',
      category: 'כללי',
      icon: Icons.science_rounded,
      color: Color(0xFF7B1FA2),
    ),
    _TipItem(
      title: 'ניקוי עלים',
      content: 'נגב עלים בבד לח פעם בשבועיים להסרת אבק. עלים נקיים סופגים אור ביעילות רבה יותר.',
      category: 'כללי',
      icon: Icons.cleaning_services_rounded,
      color: AppColors.primary,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _buildTipsData();
  }

  void _buildTipsData() {
    // General tips from routineData or plant.careTips or fallback
    final rawTips = widget.routineData?['tips'] as List?;
    if (rawTips != null && rawTips.isNotEmpty) {
      _generalTips = rawTips.cast<Map<String, dynamic>>().map((t) {
        return _TipItem(
          title: t['title'] as String? ?? '',
          content: t['content'] as String? ?? '',
          category: t['category'] as String? ?? 'כללי',
          icon: Icons.lightbulb_rounded,
          color: AppColors.accent,
        );
      }).toList();
    } else if (widget.plant.careTips.isNotEmpty) {
      _generalTips = widget.plant.careTips.asMap().entries.map((entry) {
        final icons = [
          Icons.water_drop_rounded,
          Icons.wb_sunny_rounded,
          Icons.air_rounded,
          Icons.science_rounded,
          Icons.cleaning_services_rounded,
        ];
        final colors = [
          const Color(0xFF1976D2),
          const Color(0xFFF9A825),
          const Color(0xFF26C6DA),
          const Color(0xFF7B1FA2),
          AppColors.primary,
        ];
        final i = entry.key % 5;
        return _TipItem(
          title: 'טיפ ${entry.key + 1}',
          content: entry.value,
          category: 'כללי',
          icon: icons[i],
          color: colors[i],
        );
      }).toList();
    } else {
      _generalTips = _defaultGeneralTips;
    }

    // Seasonal advice
    final rawSeasonal = widget.routineData?['seasonalAdvice'] as Map?;
    if (rawSeasonal != null) {
      _seasonalAdvice = {
        'spring': rawSeasonal['spring'] as String? ?? '',
        'summer': rawSeasonal['summer'] as String? ?? '',
        'autumn': rawSeasonal['autumn'] as String? ?? '',
        'winter': rawSeasonal['winter'] as String? ?? '',
      };
    } else {
      _seasonalAdvice = {
        'spring': 'האביב הוא עונת הגדילה – הגדל את כמות ההשקיה והדישון.',
        'summer': 'בקיץ הגן על הצמח מחום יתר ומאור שמש ישיר.',
        'autumn': 'בסתיו הפחת השקיה והכן את הצמח לשינה חורפית.',
        'winter': 'בחורף הפחת השקיה למינימום והרחק מקורות חום.',
      };
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(AppStrings.careTipsTitle, style: AppTextStyles.appBarTitle),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            onPressed: () => context.pop(),
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle: AppTextStyles.titleMedium.copyWith(color: Colors.white),
            unselectedLabelStyle: AppTextStyles.bodyMedium.copyWith(color: Colors.white60),
            tabs: const [
              Tab(text: AppStrings.generalTips),
              Tab(text: AppStrings.seasonalTips),
              Tab(text: 'פתרון בעיות'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildGeneralTab(),
            _buildSeasonalTab(),
            _buildTroubleshootingTab(),
          ],
        ),
      ),
    );
  }

  // ── Tab 1: General tips ──────────────────────────────────────────────────

  Widget _buildGeneralTab() {
    return ListView.builder(
      padding: const EdgeInsetsDirectional.all(16),
      itemCount: _generalTips.length,
      itemBuilder: (context, index) => _buildGeneralTipCard(_generalTips[index]),
    );
  }

  Widget _buildGeneralTipCard(_TipItem tip) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: BorderDirectional(
          start: BorderSide(color: tip.color, width: 4),
        ),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.all(8),
              decoration: BoxDecoration(
                color: tip.color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(tip.icon, color: tip.color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tip.title, style: AppTextStyles.titleMedium),
                  const SizedBox(height: 6),
                  Text(tip.content, style: AppTextStyles.bodyMedium),
                  if (tip.category.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: tip.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(tip.category,
                          style: AppTextStyles.labelSmall
                              .copyWith(color: tip.color)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab 2: Seasonal ──────────────────────────────────────────────────────

  Widget _buildSeasonalTab() {
    final seasons = [
      _SeasonData(
        name: AppStrings.spring,
        key: 'spring',
        color: const Color(0xFF43A047),
        icon: Icons.local_florist_rounded,
        bgColor: const Color(0xFFE8F5E9),
      ),
      _SeasonData(
        name: AppStrings.summer,
        key: 'summer',
        color: const Color(0xFFF9A825),
        icon: Icons.wb_sunny_rounded,
        bgColor: const Color(0xFFFFF8E1),
      ),
      _SeasonData(
        name: AppStrings.autumn,
        key: 'autumn',
        color: const Color(0xFFE65100),
        icon: Icons.ac_unit_rounded,
        bgColor: const Color(0xFFFBE9E7),
      ),
      _SeasonData(
        name: AppStrings.winter,
        key: 'winter',
        color: const Color(0xFF1565C0),
        icon: Icons.cloud_rounded,
        bgColor: const Color(0xFFE3F2FD),
      ),
    ];

    return ListView.builder(
      padding: const EdgeInsetsDirectional.all(16),
      itemCount: seasons.length,
      itemBuilder: (context, index) {
        final s = seasons[index];
        return _buildSeasonCard(s, _seasonalAdvice[s.key] ?? '');
      },
    );
  }

  Widget _buildSeasonCard(_SeasonData season, String advice) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 14),
      decoration: BoxDecoration(
        color: season.bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: season.color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
              color: season.color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.all(10),
                  decoration: BoxDecoration(
                    color: season.color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(season.icon, color: season.color, size: 22),
                ),
                const SizedBox(width: 12),
                Text(season.name,
                    style: AppTextStyles.headlineSmall
                        .copyWith(color: season.color)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              advice.isNotEmpty ? advice : 'אין עצות עונתיות זמינות.',
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab 3: Troubleshooting ───────────────────────────────────────────────

  Widget _buildTroubleshootingTab() {
    return ListView.builder(
      padding: const EdgeInsetsDirectional.all(16),
      itemCount: _troubleshootingItems.length,
      itemBuilder: (context, index) {
        final item = _troubleshootingItems[index];
        return _buildTroubleshootingTile(item);
      },
    );
  }

  Widget _buildTroubleshootingTile(_TroubleshootingItem item) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 0),
          childrenPadding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 14),
          leading: Container(
            padding: const EdgeInsetsDirectional.all(8),
            decoration: BoxDecoration(
              color: item.color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: item.color, size: 20),
          ),
          title: Text(item.title, style: AppTextStyles.titleMedium),
          iconColor: item.color,
          collapsedIconColor: AppColors.textHint,
          children: [
            const Divider(color: AppColors.borderLight, height: 1),
            const SizedBox(height: 12),
            _buildSubSection(
              Icons.visibility_rounded,
              'תסמינים',
              item.symptoms,
              const Color(0xFF1976D2),
            ),
            const SizedBox(height: 10),
            _buildSubSection(
              Icons.psychology_rounded,
              'סיבות',
              item.causes,
              const Color(0xFFF57C00),
            ),
            const SizedBox(height: 10),
            _buildSubSection(
              Icons.check_circle_rounded,
              'פתרונות',
              item.solutions,
              AppColors.success,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubSection(
      IconData icon, String label, String content, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style:
                      AppTextStyles.titleSmall.copyWith(color: color)),
              const SizedBox(height: 3),
              Text(content, style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Data classes ────────────────────────────────────────────────────────────

class _TipItem {
  final String title;
  final String content;
  final String category;
  final IconData icon;
  final Color color;

  const _TipItem({
    required this.title,
    required this.content,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class _SeasonData {
  final String name;
  final String key;
  final Color color;
  final IconData icon;
  final Color bgColor;

  const _SeasonData({
    required this.name,
    required this.key,
    required this.color,
    required this.icon,
    required this.bgColor,
  });
}

class _TroubleshootingItem {
  final String title;
  final IconData icon;
  final Color color;
  final String symptoms;
  final String causes;
  final String solutions;

  const _TroubleshootingItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.symptoms,
    required this.causes,
    required this.solutions,
  });
}
