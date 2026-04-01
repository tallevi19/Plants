import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/info_row.dart';

class PlantDetailsScreen extends StatelessWidget {
  final PlantIdentification plant;

  const PlantDetailsScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            _buildSliverAppBar(context),
            _buildSliverTabBar(),
          ],
          body: TabBarView(
            children: [
              _OverviewTab(plant: plant),
              _CareTab(plant: plant),
              _FactsTab(plant: plant),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomButtons(context),
      ),
    );
  }

  // ── sliver app bar with image ──────────────────────────────────────────────

  SliverAppBar _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      title: Text(AppStrings.plantDetails, style: AppTextStyles.appBarTitle),
      centerTitle: true,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            _buildHeroImage(),
            // Bottom gradient overlay for text legibility
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 110,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.75),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Plant name + scientific name overlaid at the bottom
            PositionedDirectional(
              start: 16,
              end: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    plant.name,
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (plant.scientificName.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      plant.scientificName,
                      style: AppTextStyles.scientificName.copyWith(
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildHeroImage() {
    if (plant.imagePath.isNotEmpty) {
      final file = File(plant.imagePath);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    return Container(
      color: AppColors.secondaryLight.withOpacity(0.3),
      child: const Center(
        child: Icon(
          Icons.local_florist_rounded,
          size: 72,
          color: AppColors.primary,
        ),
      ),
    );
  }

  // ── tab bar ────────────────────────────────────────────────────────────────

  SliverPersistentHeader _buildSliverTabBar() {
    return SliverPersistentHeader(
      delegate: _StickyTabBarDelegate(
        TabBar(
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: AppTextStyles.titleMedium,
          unselectedLabelStyle: AppTextStyles.titleMedium,
          tabs: const [
            Tab(text: 'סקירה'),
            Tab(text: 'טיפוח'),
            Tab(text: 'עובדות'),
          ],
        ),
      ),
      pinned: true,
    );
  }

  // ── bottom action buttons ──────────────────────────────────────────────────

  Widget _buildBottomButtons(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          end: 16,
          top: 12,
          bottom: 12,
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlineGradientButton(
                text: 'תובנות בריאות',
                icon: Icons.favorite_rounded,
                height: 52,
                onPressed: () =>
                    context.push('/health-insights', extra: plant),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GradientButton(
                text: 'שגרת טיפוח',
                icon: Icons.calendar_today_rounded,
                height: 52,
                onPressed: () => context.push('/care-routine', extra: plant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── sticky tab bar delegate ────────────────────────────────────────────────────

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  const _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.surface,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar;
}

// ══════════════════════════════════════════════════════════════════════════════
// TAB 1 – Overview
// ══════════════════════════════════════════════════════════════════════════════

class _OverviewTab extends StatelessWidget {
  final PlantIdentification plant;

  const _OverviewTab({required this.plant});

  @override
  Widget build(BuildContext context) {
    final isToxic = plant.toxicity.isNotEmpty &&
        plant.toxicity.toLowerCase() != 'לא' &&
        plant.toxicity.toLowerCase() != 'לא רעיל' &&
        plant.toxicity.toLowerCase() != 'no' &&
        plant.toxicity.toLowerCase() != 'none';

    return ListView(
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        top: 20,
        bottom: 32,
      ),
      children: [
        // Description
        if (plant.description.isNotEmpty) ...[
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.description,
                    style: AppTextStyles.titleLarge),
                const SizedBox(height: 8),
                Text(
                  plant.description,
                  style: AppTextStyles.bodyMedium,
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Chips row: family, origin, toxicity
        Wrap(
          spacing: 8,
          runSpacing: 8,
          textDirection: TextDirection.rtl,
          children: [
            if (plant.family.isNotEmpty)
              TagChip(
                label: plant.family,
                icon: Icons.account_tree_rounded,
                color: AppColors.primary,
              ),
            if (plant.origin.isNotEmpty)
              TagChip(
                label: plant.origin,
                icon: Icons.place_rounded,
                color: AppColors.info,
              ),
            if (plant.toxicity.isNotEmpty)
              TagChip(
                label: plant.toxicity,
                icon: isToxic ? Icons.warning_rounded : Icons.check_circle_rounded,
                color: isToxic ? AppColors.error : AppColors.success,
              ),
          ],
        ),
        const SizedBox(height: 16),

        // Confidence row
        _SectionCard(
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.verified_rounded,
                    color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.confidence,
                        style: AppTextStyles.labelMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${plant.confidence.toStringAsFixed(0)}%',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: plant.confidence / 100,
                    minHeight: 8,
                    backgroundColor: AppColors.primary.withOpacity(0.12),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// TAB 2 – Care
// ══════════════════════════════════════════════════════════════════════════════

class _CareTab extends StatelessWidget {
  final PlantIdentification plant;

  const _CareTab({required this.plant});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.only(
        start: 0,
        end: 0,
        top: 16,
        bottom: 32,
      ),
      children: [
        InfoCard(
          title: AppStrings.careInfo,
          children: [
            InfoRow(
              icon: Icons.water_drop_rounded,
              label: AppStrings.wateringFrequency,
              value: plant.wateringFrequency,
              iconColor: AppColors.info,
            ),
            InfoRow(
              icon: Icons.wb_sunny_rounded,
              label: AppStrings.sunlight,
              value: plant.sunlight,
              iconColor: AppColors.accentLight,
            ),
            InfoRow(
              icon: Icons.water_rounded,
              label: AppStrings.humidity,
              value: plant.humidity,
              iconColor: AppColors.info,
            ),
            InfoRow(
              icon: Icons.thermostat_rounded,
              label: AppStrings.temperature,
              value: plant.temperature,
              iconColor: AppColors.error,
            ),
            InfoRow(
              icon: Icons.grass_rounded,
              label: AppStrings.soilType,
              value: plant.soilType,
              iconColor: AppColors.primaryDark,
            ),
            InfoRow(
              icon: Icons.eco_rounded,
              label: AppStrings.fertilizing,
              value: '',
              iconColor: AppColors.success,
            ),
            InfoRow(
              icon: Icons.content_cut_rounded,
              label: AppStrings.pruning,
              value: '',
              iconColor: AppColors.textSecondary,
              isLast: true,
            ),
          ],
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// TAB 3 – Facts
// ══════════════════════════════════════════════════════════════════════════════

class _FactsTab extends StatelessWidget {
  final PlantIdentification plant;

  const _FactsTab({required this.plant});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        top: 20,
        bottom: 32,
      ),
      children: [
        // Quick facts grid
        _buildFactsGrid(),
        const SizedBox(height: 20),

        // Care tips
        if (plant.careTips.isNotEmpty) ...[
          _buildCareTipsCard(),
        ],
      ],
    );
  }

  Widget _buildFactsGrid() {
    final facts = <_FactItem>[
      if (plant.growthRate.isNotEmpty)
        _FactItem(
          icon: Icons.trending_up_rounded,
          label: AppStrings.growthRate,
          value: plant.growthRate,
          color: AppColors.success,
        ),
      if (plant.bloomSeason.isNotEmpty)
        _FactItem(
          icon: Icons.local_florist_rounded,
          label: AppStrings.bloomSeason,
          value: plant.bloomSeason,
          color: AppColors.accent,
        ),
      if (plant.family.isNotEmpty)
        _FactItem(
          icon: Icons.account_tree_rounded,
          label: AppStrings.family,
          value: plant.family,
          color: AppColors.primary,
        ),
      if (plant.origin.isNotEmpty)
        _FactItem(
          icon: Icons.place_rounded,
          label: AppStrings.origin,
          value: plant.origin,
          color: AppColors.info,
        ),
    ];

    if (facts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('עובדות מהירות', style: AppTextStyles.titleLarge),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
          ),
          itemCount: facts.length,
          itemBuilder: (context, index) => _buildFactCard(facts[index]),
        ),
      ],
    );
  }

  Widget _buildFactCard(_FactItem fact) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: fact.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(fact.icon, size: 16, color: fact.color),
          ),
          const SizedBox(height: 6),
          Text(fact.label, style: AppTextStyles.labelSmall),
          const SizedBox(height: 2),
          Text(
            fact.value,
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

  Widget _buildCareTipsCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.careTips, style: AppTextStyles.titleLarge),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            children: plant.careTips.asMap().entries.map((entry) {
              final isLast = entry.key == plant.careTips.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 16,
                      top: 10,
                      bottom: 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin:
                              const EdgeInsetsDirectional.only(end: 10, top: 2),
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.primary.withOpacity(0.4)),
                          ),
                          child: Center(
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: AppTextStyles.bodyMedium,
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast) const Divider(height: 1, indent: 46),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ── reusable section card ──────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
}

// ── local data class ───────────────────────────────────────────────────────────

class _FactItem {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _FactItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}
