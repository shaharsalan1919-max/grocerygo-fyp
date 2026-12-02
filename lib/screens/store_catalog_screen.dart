import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';

class StoreCatalogScreen extends StatefulWidget {
  const StoreCatalogScreen({super.key, required this.store});

  final Store store;

  @override
  State<StoreCatalogScreen> createState() => _StoreCatalogScreenState();
}

class _StoreCatalogScreenState extends State<StoreCatalogScreen> {
  String _selectedCategory = 'All';
  String _searchText = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final store = widget.store;
    final categories = <String>{
      'All',
      ...store.catalog.map((p) => p.category),
    }.toList();

    final items = store.catalog.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final q = _searchText.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const AppIcon(
            AppIconKind.arrowLeft,
            size: 21,
            color: AppColors.textPrimary,
          ),
        ),
        title: Row(
          children: [
            EmojiSquare(emoji: store.emoji, size: 36, fontSize: 18, radius: 10),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle,
                  ),
                  Text(
                    '${store.etaMinutes} · ${store.distanceKm} km',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                state.cartItemCount > 0 ? 114 : 28,
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          PillBadge(label: store.discountBadge),
                          PillBadge(
                            label: '${store.rating} (${store.reviewCount})',
                            icon: AppIconKind.star,
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.textPrimary,
                            uppercase: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(store.tagline, style: AppTextStyles.body),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const AppIcon(
                            AppIconKind.savings,
                            size: 16,
                            color: AppColors.successDeep,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              store.priceTierNote,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.successDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchText = v),
                  decoration: InputDecoration(
                    hintText: 'Search staples in ${store.shortName}...',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(13),
                      child: AppIcon(
                        AppIconKind.search,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                    ),
                    suffixIcon: _searchText.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchText = '');
                            },
                            icon: const AppIcon(
                              AppIconKind.close,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final active = cat == _selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: active,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: active ? AppColors.primary : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : AppColors.textPrimary,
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
                if (items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const EmojiSquare(emoji: '🔍', size: 54, fontSize: 26),
                        const SizedBox(height: 12),
                        const Text(
                          'No matching essentials',
                          style: AppTextStyles.cardTitle,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try clearing your filter or searching another packaged staple.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        SecondaryPillButton(
                          label: 'Reset filters',
                          expanded: false,
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _selectedCategory = 'All';
                              _searchText = '';
                            });
                          },
                        ),
                      ],
                    ),
                  )
                else
                  for (final product in items)
                    _buildProductRow(state, product),
              ],
            ),
            if (state.cartItemCount > 0)
              Positioned(
                left: 20,
                right: 20,
                bottom: 16,
                child: PrimaryPillButton(
                  label:
                      'View cart (${state.cartItemCount}) · ${formatPkr(state.cartSubtotal)}',
                  icon: AppIconKind.cart,
                  onPressed: () {
                    state.setTab(2);
                    Navigator.of(context).pop();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductRow(GroceryGoState state, GroceryProduct product) {
    final qty = state.quantityInCart(product.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          EmojiSquare(emoji: product.emoji, size: 52, fontSize: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTextStyles.cardTitle),
                const SizedBox(height: 2),
                Text(
                  '${product.unit} · ${formatOrderCount(product.orderCount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatPkr(product.price),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    Text(
                      formatPkr(product.compareAtPrice),
                      style: const TextStyle(
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (qty == 0)
            FilledButton.icon(
              onPressed: () {
                state.addToCart(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Added ${product.name} (${formatPkr(product.price)})',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              icon: const AppIcon(
                AppIconKind.plus,
                size: 16,
                color: Colors.white,
              ),
              label: const Text('Add'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: const StadiumBorder(),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Decrease quantity',
                    constraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                    onPressed: () => state.decrementCartItem(product.id),
                    icon: const AppIcon(
                      AppIconKind.minus,
                      size: 16,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  Text(
                    '$qty',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Increase quantity',
                    constraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                    onPressed: () => state.addToCart(product),
                    icon: const AppIcon(
                      AppIconKind.plus,
                      size: 16,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
