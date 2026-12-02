import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';
import 'store_catalog_screen.dart';

class StoresScreen extends StatelessWidget {
  const StoresScreen({super.key});

  void _openCatalog(BuildContext context, Store store) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StoreCatalogScreen(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final stores = state.filteredStores;
    final selectedStore = stores
        .where((s) => s.id == state.selectedStoreId)
        .cast<Store?>()
        .firstOrNull;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EyebrowLabel('SECTOR G-13 PARTNERS'),
          const SizedBox(height: 6),
          Text(
            'Stores near\n${state.selectedLocation.neighborhood}, Islamabad',
            style: AppTextStyles.screenTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap a map pin or choose a verified G-13 store for packaged pantry & household essentials.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 16),
          G13MapPreview(
            userX: state.selectedLocation.mapX,
            userY: state.selectedLocation.mapY,
            height: 205,
            showUserAsRoundedPin: false,
            stores: stores,
            selectedStoreId: state.selectedStoreId,
            locationPillText: selectedStore != null
                ? '${selectedStore.name} · ${selectedStore.etaMinutes}'
                : '${stores.length} stores delivering to ${state.selectedLocation.neighborhood}',
            onStorePinTap: (store) => state.selectStore(store.id),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: StoreFilter.values.map((filter) {
                final selected = state.storeFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter.label),
                    selected: selected,
                    onSelected: (_) => state.setStoreFilter(filter),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          for (final store in stores) _buildStoreCard(context, state, store),
        ],
      ),
    );
  }

  Widget _buildStoreCard(
    BuildContext context,
    GroceryGoState state,
    Store store,
  ) {
    final isHighlighted = state.selectedStoreId == store.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: isHighlighted ? AppColors.surfaceTint : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: InkWell(
          onTap: () {
            state.selectStore(store.id);
            _openCatalog(context, store);
          },
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(
                color: isHighlighted ? AppColors.primary : AppColors.border,
                width: isHighlighted ? 1.6 : 1.1,
              ),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EmojiSquare(
                      emoji: store.emoji,
                      size: 48,
                      fontSize: 24,
                      backgroundColor: AppColors.surfaceWarm,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(store.name,
                                    style: AppTextStyles.cardTitle),
                              ),
                              const SizedBox(width: 8),
                              PillBadge(label: store.discountBadge),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(store.tagline, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _metaChip(AppIconKind.star, AppColors.ratingAmber,
                              '${store.rating}'),
                          _metaChip(AppIconKind.locationPin, AppColors.primary,
                              '${store.distanceKm} km'),
                          _metaChip(AppIconKind.clock, AppColors.textSecondary,
                              store.etaMinutes),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Shop',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        SizedBox(width: 4),
                        AppIcon(
                          AppIconKind.arrowRight,
                          size: 15,
                          color: AppColors.primaryDeep,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon(
                        AppIconKind.savings,
                        size: 14,
                        color: AppColors.successDeep,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          store.priceTierNote,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.successDeep,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaChip(AppIconKind icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 13.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
