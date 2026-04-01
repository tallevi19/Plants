import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/plant_identification.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/plant_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<PlantIdentification> _allPlants = [];
  List<PlantIdentification> _filteredPlants = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadIdentifications();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadIdentifications() async {
    setState(() => _isLoading = true);
    final plants = await StorageService.getIdentifications();
    if (mounted) {
      setState(() {
        _allPlants = plants;
        _filteredPlants = plants;
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredPlants = _allPlants;
      } else {
        _filteredPlants = _allPlants
            .where((p) =>
                p.name.toLowerCase().contains(query) ||
                p.scientificName.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  Future<void> _deletePlant(PlantIdentification plant) async {
    await StorageService.deleteIdentification(plant.id);
    if (!mounted) return;
    setState(() {
      _allPlants.removeWhere((p) => p.id == plant.id);
      _filteredPlants.removeWhere((p) => p.id == plant.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.deletedSuccessfully,
          style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
          textDirection: TextDirection.rtl,
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.historyTitle, style: AppTextStyles.appBarTitle),
        backgroundColor: AppColors.primary,
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : Column(
              children: [
                _buildSearchBar(),
                if (_allPlants.isNotEmpty) _buildCountBadge(),
                Expanded(
                  child: _filteredPlants.isEmpty
                      ? _buildEmptyState()
                      : _buildPlantList(),
                ),
              ],
            ),
    );
  }

  // ── search bar ─────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        bottom: 16,
        top: 8,
      ),
      child: TextField(
        controller: _searchController,
        textDirection: TextDirection.rtl,
        style: AppTextStyles.bodyMedium,
        decoration: InputDecoration(
          hintText: AppStrings.historySearch,
          hintStyle: AppTextStyles.hint,
          hintTextDirection: TextDirection.rtl,
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: AppColors.textHint),
                  onPressed: _searchController.clear,
                )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.primaryLight, width: 1.5),
          ),
        ),
      ),
    );
  }

  // ── count badge ────────────────────────────────────────────────────────────

  Widget _buildCountBadge() {
    final isFiltering = _searchController.text.trim().isNotEmpty;
    final label = isFiltering
        ? '${_filteredPlants.length} מתוך ${_allPlants.length} צמחים'
        : 'סה"כ ${_allPlants.length} צמחים';

    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsetsDirectional.only(
        start: 20,
        end: 20,
        top: 10,
        bottom: 10,
      ),
      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_florist_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── empty state ────────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    final isSearching = _searchController.text.trim().isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSearching
                  ? Icons.search_off_rounded
                  : Icons.local_florist_outlined,
              size: 80,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 20),
            Text(
              isSearching
                  ? 'לא נמצאו תוצאות לחיפוש'
                  : AppStrings.historyEmpty,
              style:
                  AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }

  // ── plant list ─────────────────────────────────────────────────────────────

  Widget _buildPlantList() {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadIdentifications,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: _filteredPlants.length,
        itemBuilder: (context, index) =>
            _buildDismissibleCard(_filteredPlants[index]),
      ),
    );
  }

  Widget _buildDismissibleCard(PlantIdentification plant) {
    return Dismissible(
      key: ValueKey(plant.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsetsDirectional.only(end: 20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_rounded, color: Colors.white, size: 28),
            SizedBox(height: 4),
            Text(
              'מחק',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text('מחיקת צמח', style: AppTextStyles.headlineSmall),
              content: Text(
                'האם למחוק את "${plant.name}" מהיסטוריה?',
                style: AppTextStyles.bodyMedium,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(
                    AppStrings.cancel,
                    style: AppTextStyles.labelLarge
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(
                    AppStrings.delete,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      onDismissed: (_) => _deletePlant(plant),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: PlantCard(
          plant: plant,
          compact: true,
          onTap: () => context.push('/results', extra: plant),
        ),
      ),
    );
  }
}
