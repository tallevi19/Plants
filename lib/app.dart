import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/models/plant_identification.dart';
import 'core/models/diary_entry.dart';

import 'features/splash/splash_screen.dart';
import 'features/home/home_screen.dart';
import 'features/results/results_screen.dart';
import 'features/history/history_screen.dart';
import 'features/details/plant_details_screen.dart';
import 'features/details/plant_characteristics_screen.dart';
import 'features/health/health_insights_screen.dart';
import 'features/health/health_score_trend_screen.dart';
import 'features/health/status_breakdown_screen.dart';
import 'features/routines/care_routine_screen.dart';
import 'features/routines/daily_routine_screen.dart';
import 'features/routines/weekly_routine_screen.dart';
import 'features/routines/recommended_supplies_screen.dart';
import 'features/routines/care_tips_screen.dart';
import 'features/diary/diary_screen.dart';
import 'features/diary/todays_entries_screen.dart';
import 'features/progress/progress_screen.dart';
import 'features/chat/chat_screen.dart';

class PlantIdentifierApp extends StatelessWidget {
  const PlantIdentifierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      locale: const Locale('he'),
      supportedLocales: const [
        Locale('he'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _buildTheme(),
      routerConfig: _router,
    );
  }

  ThemeData _buildTheme() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.rubikTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.rubik(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.rubik(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.cardBackground,
        elevation: 2,
        shadowColor: AppColors.shadow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.rubik(color: AppColors.textHint, fontSize: 14),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.chipBackground,
        side: const BorderSide(color: AppColors.chipBorder),
        labelStyle: GoogleFonts.rubik(
          fontSize: 12,
          color: AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.bottomNavBackground,
        selectedItemColor: AppColors.bottomNavSelected,
        unselectedItemColor: AppColors.bottomNavUnselected,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: GoogleFonts.rubik(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.rubik(
          fontSize: 11,
          fontWeight: FontWeight.w400,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: GoogleFonts.rubik(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static final GoRouter _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/diary',
            builder: (context, state) => const DiaryScreen(),
          ),
          GoRoute(
            path: '/progress',
            builder: (context, state) => const ProgressScreen(),
          ),
          GoRoute(
            path: '/chat',
            builder: (context, state) => const ChatScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/results',
        builder: (context, state) {
          final plant = state.extra as PlantIdentification;
          return ResultsScreen(plant: plant);
        },
      ),
      GoRoute(
        path: '/plant-details',
        builder: (context, state) {
          final plant = state.extra as PlantIdentification;
          return PlantDetailsScreen(plant: plant);
        },
      ),
      GoRoute(
        path: '/plant-characteristics',
        builder: (context, state) {
          final plant = state.extra as PlantIdentification;
          return PlantCharacteristicsScreen(plant: plant);
        },
      ),
      GoRoute(
        path: '/health-insights',
        builder: (context, state) {
          final plant = state.extra as PlantIdentification;
          return HealthInsightsScreen(plant: plant);
        },
      ),
      GoRoute(
        path: '/health-trend',
        builder: (context, state) {
          final plant = state.extra as PlantIdentification;
          return HealthScoreTrendScreen(plant: plant);
        },
      ),
      GoRoute(
        path: '/status-breakdown',
        builder: (context, state) {
          final plant = state.extra as PlantIdentification;
          return StatusBreakdownScreen(plant: plant);
        },
      ),
      GoRoute(
        path: '/care-routine',
        builder: (context, state) {
          final plant = state.extra as PlantIdentification;
          return CareRoutineScreen(plant: plant);
        },
      ),
      GoRoute(
        path: '/daily-routine',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            return DailyRoutineScreen(
              plant: extra['plant'] as PlantIdentification,
              routineData: extra['routineData'] as Map<String, dynamic>?,
            );
          }
          return DailyRoutineScreen(plant: extra as PlantIdentification);
        },
      ),
      GoRoute(
        path: '/weekly-routine',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            return WeeklyRoutineScreen(
              plant: extra['plant'] as PlantIdentification,
              routineData: extra['routineData'] as Map<String, dynamic>?,
            );
          }
          return WeeklyRoutineScreen(plant: extra as PlantIdentification);
        },
      ),
      GoRoute(
        path: '/recommended-supplies',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            return RecommendedSuppliesScreen(
              plant: extra['plant'] as PlantIdentification,
              routineData: extra['routineData'] as Map<String, dynamic>?,
            );
          }
          return RecommendedSuppliesScreen(plant: extra as PlantIdentification);
        },
      ),
      GoRoute(
        path: '/care-tips',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            return CareTipsScreen(
              plant: extra['plant'] as PlantIdentification,
              routineData: extra['routineData'] as Map<String, dynamic>?,
            );
          }
          return CareTipsScreen(plant: extra as PlantIdentification);
        },
      ),
      GoRoute(
        path: '/todays-entries',
        builder: (context, state) => const TodaysEntriesScreen(),
      ),
    ],
  );
}

class MainScaffold extends StatefulWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  static const List<String> _routes = [
    '/home',
    '/history',
    '/diary',
    '/progress',
    '/chat',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowDark,
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() => _selectedIndex = index);
            context.go(_routes[index]);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              activeIcon: Icon(Icons.home_rounded),
              label: AppStrings.navHome,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              activeIcon: Icon(Icons.history_rounded),
              label: AppStrings.navHistory,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.book_rounded),
              activeIcon: Icon(Icons.book_rounded),
              label: AppStrings.navDiary,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.trending_up_rounded),
              activeIcon: Icon(Icons.trending_up_rounded),
              label: AppStrings.navProgress,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_rounded),
              activeIcon: Icon(Icons.chat_bubble_rounded),
              label: AppStrings.navChat,
            ),
          ],
        ),
      ),
    );
  }
}
