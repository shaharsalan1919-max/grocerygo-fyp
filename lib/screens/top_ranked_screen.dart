import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';

class TopRankedScreen extends StatefulWidget {
  const TopRankedScreen({
    super.key,
    this.initialFilter = TopRankedFilter.all,
  });

  final TopRankedFilter initialFilter;

  @override
  State<TopRankedScreen> createState() => _TopRankedScreenState();
}

class _TopRankedScreenState extends State<TopRankedScreen> {
  late TopRankedFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final ranked = state.getRankedProducts(_filter);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const AppIcon(
            AppIconKind.arrowLeft,
            size: 21,
            color: AppColors.textPrimary,
          ),
        ),
        title: const Row(
          children: [
            Text('🏆 ', style: TextStyle(fontSize: 19)),
            Expanded(
              child: Text(
                'Top Ranked in G-13',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sectionTitle,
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
                8,
                20,
                state.cartItemCount > 0 ? 112 : 32,
              ),
              children: [
                const EyebrowLabel('MOST ORDERED · SECTOR G-13'),
                const SizedBox(height: 6),
                const Text(
                  'Trusted daily staples,\n1 tap to your cart',
                  style: AppTextStyles.screenTitle,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ranked by live household order volume and ratings across G-13/1 to G-13/4.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: TopRankedFilter.values.map((f) {
                    final active = f == _filter;
                    return ChoiceChip(
                      label: Text(f.label),
                      selected: active,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: active ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: active ? Colors.white : AppColors.textPrimary,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      showCheckmark: false,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                for (final entry in ranked) _buildRankedCard(state, entry),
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

  Widget _buildRankedCard(GroceryGoState state, RankedProduct entry) {
    final product = entry.product;
    final qty = state.quantityInCart(product.id);
    final isTopThree = entry.rank <= 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isTopThree
              ? AppColors.primary.withValues(alpha: 0.32)
              : AppColors.border,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              EmojiSquare(
                emoji: product.emoji,
                size: 54,
                fontSize: 26,
                backgroundColor: AppColors.surfaceWarm,
              ),
              Positioned(
                left: -6,
                top: -6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color:
                        isTopThree ? AppColors.primary : AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    '#${entry.rank}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: 2),
                Text(
                  '${product.storeName} · ${product.unit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PillBadge(
                      label: formatOrderCount(product.orderCount),
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primaryDeep,
                      uppercase: false,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppIcon(
                          AppIconKind.star,
                          size: 13,
                          color: AppColors.ratingAmber,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${product.rating}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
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
                size: 15,
                color: Colors.white,
              ),
              label: const Text('Add'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 13),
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
                      size: 15,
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
                      size: 15,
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
