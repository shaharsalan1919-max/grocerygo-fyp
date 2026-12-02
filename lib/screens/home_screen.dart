import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';
import 'compare_budget_screen.dart';
import 'store_catalog_screen.dart';
import 'top_ranked_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openStore(Store store) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StoreCatalogScreen(store: store)),
    );
  }

  void _openCompare() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CompareBudgetScreen()),
    );
  }

  void _openTopRanked([TopRankedFilter filter = TopRankedFilter.all]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopRankedScreen(initialFilter: filter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final quotes = state.compareStores();
    final topSavingsPct = quotes.isNotEmpty ? quotes.first.savingsPercent : 18;
    final query = state.homeSearchQuery.trim();
    final greeting = state.isGuest
        ? "What's on your list?"
        : "What's on your list, ${state.profile.firstName}?";

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EyebrowLabel(
            'DELIVERING IN ${state.selectedLocation.neighborhood.toUpperCase()} · ISLAMABAD',
            color: AppColors.successDeep,
          ),
          const SizedBox(height: 6),
          Text(greeting, style: AppTextStyles.screenTitle),
          const SizedBox(height: 14),

          // Search bar + 1-tap Top Ranked pill
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('home_search_input'),
                  controller: _searchController,
                  onChanged: state.setHomeSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search oil, atta, tea, dishwash...',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: AppIcon(
                        AppIconKind.search,
                        size: 19,
                        color: AppColors.primary,
                      ),
                    ),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              state.setHomeSearchQuery('');
                            },
                            icon: const AppIcon(
                              AppIconKind.close,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: InkWell(
                  key: const Key('home_top_ranked_pill'),
                  onTap: () => _openTopRanked(TopRankedFilter.mostOrdered),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      boxShadow: AppShadows.primaryGlow,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🔥', style: TextStyle(fontSize: 15)),
                        SizedBox(width: 5),
                        Text(
                          'Ranked',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (query.isNotEmpty)
            _buildSearchResults(state, query)
          else ...[
            _buildPromoBanner(topSavingsPct),
            const SizedBox(height: 20),
            _buildMostOrderedSection(state),
            const SizedBox(height: 20),
            _buildStoresSection(state),
            const SizedBox(height: 16),
            _buildRepeatsBanner(state),
            const SizedBox(height: 16),
            _buildCompareBudgetCard(state, topSavingsPct),
          ],
        ],
      ),
    );
  }

  Widget _buildPromoBanner(int topSavingsPct) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const EmojiSquare(
            emoji: '📦',
            size: 46,
            fontSize: 23,
            backgroundColor: AppColors.surface,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GroceryGo G-13 Stock-Up · Save up to $topSavingsPct%',
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: 2),
                const Text(
                  'Monthly cooking oil, atta, rice & dishwash bundles · Free delivery over Rs. 2,000.',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMostOrderedSection(GroceryGoState state) {
    final rankedItems = state.topOrderedPreview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EyebrowLabel('TOP RANKED · 1-TAP ORDER'),
                  SizedBox(height: 2),
                  Text(
                    '🔥 Most Ordered in G-13',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sectionTitle,
                  ),
                ],
              ),
            ),
            TextButton(
              key: const Key('home_most_ordered_see_all'),
              onPressed: () => _openTopRanked(),
              child: const Text(
                'See all',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 194,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: rankedItems.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final ranked = rankedItems[index];
              final product = ranked.product;
              final qty = state.quantityInCart(product.id);

              return Container(
                width: 184,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: ranked.rank <= 3
                        ? AppColors.primary.withValues(alpha: 0.28)
                        : AppColors.border,
                  ),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            EmojiSquare(
                              emoji: product.emoji,
                              size: 42,
                              fontSize: 21,
                              radius: 12,
                            ),
                            Positioned(
                              left: -5,
                              top: -5,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                                child: Text(
                                  '#${ranked.rank}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        FilledButton(
                          key: Key('quick_add_${product.id}'),
                          onPressed: () {
                            state.addToCart(product);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                margin:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 102),
                                content: Text(
                                  'Added ${product.name} · ${formatPkr(product.price)}',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: qty > 0
                                ? AppColors.textPrimary
                                : AppColors.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(44, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            tapTargetSize: MaterialTapTargetSize.padded,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            qty > 0 ? '+1 ($qty)' : '+ Add',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    PillBadge(
                      label: formatOrderCount(product.orderCount),
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primaryDeep,
                      uppercase: false,
                    ),
                    const Spacer(),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.unit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          formatPkr(product.price),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            formatPkr(product.compareAtPrice),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStoresSection(GroceryGoState state) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Shop G-13 stores', style: AppTextStyles.sectionTitle),
              ),
              PillBadge(
                label: '${state.allStores.length} OPEN NOW',
                backgroundColor: AppColors.successSoft,
                foregroundColor: AppColors.successDeep,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Order packaged pantry & household essentials from verified Sector G-13 partners.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 14),
          Row(
            children: state.allStores.map((store) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: store == state.allStores.last ? 0 : 8,
                  ),
                  child: Material(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: InkWell(
                      key: Key('home_store_${store.id}'),
                      onTap: () => _openStore(store),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            EmojiSquare(
                              emoji: store.emoji,
                              size: 36,
                              fontSize: 19,
                              radius: 10,
                              backgroundColor: AppColors.surfaceWarm,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              store.shortName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              store.etaMinutes,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          PrimaryPillButton(
            label: 'Browse all G-13 stores',
            trailingIcon: AppIconKind.arrowRight,
            onPressed: () => state.setTab(1),
          ),
        ],
      ),
    );
  }

  Widget _buildRepeatsBanner(GroceryGoState state) {
    return Material(
      color: AppColors.surfaceWarm,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: InkWell(
        key: const Key('home_repeat_shortcuts_card'),
        onTap: () => state.setTab(3),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const IconSquare(
                icon: AppIconKind.repeats,
                size: 46,
                iconSize: 22,
                radius: 14,
                backgroundColor: AppColors.primary,
                iconColor: Colors.white,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Repeat Shortcuts',
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${state.repeatCount} packaged staples ready to add in 1 tap',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const AppIcon(
                AppIconKind.chevronRight,
                size: 18,
                color: AppColors.primaryDeep,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompareBudgetCard(GroceryGoState state, int topSavingsPct) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: InkWell(
        key: const Key('home_compare_budget_card'),
        onTap: _openCompare,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Compare smarter & plan budget',
                      style: AppTextStyles.sectionTitle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PillBadge(
                    label: 'SAVE UP TO $topSavingsPct%',
                    backgroundColor: AppColors.successSoft,
                    foregroundColor: AppColors.successDeep,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Compare oil, atta, rice & dishwash baskets across G-13 stores and track your weekly PKR cap.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Basket: ${formatPkr(state.cartTotal)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Weekly Cap: ${formatPkr(state.weeklyBudget)}/wk',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        value: state.budgetUsageRatio,
                        minHeight: 8,
                        backgroundColor: AppColors.surface,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          state.isOverBudget
                              ? AppColors.error
                              : AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SecondaryPillButton(
                label: 'Compare stores & set budget',
                icon: AppIconKind.compare,
                backgroundColor: AppColors.surfaceTint,
                foregroundColor: AppColors.primaryDeep,
                borderColor: AppColors.primary.withValues(alpha: 0.35),
                onPressed: _openCompare,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(GroceryGoState state, String query) {
    final stores = state.matchingStores;
    final products = state.matchingProducts;

    if (stores.isEmpty && products.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const EmojiSquare(emoji: '🔍', size: 54, fontSize: 26),
            const SizedBox(height: 12),
            Text('No results for "$query"', style: AppTextStyles.cardTitle),
            const SizedBox(height: 6),
            const Text(
              'Try searching for cooking oil, atta, Tapal tea, sugar, biscuits, or Lemon Max.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 14),
            SecondaryPillButton(
              label: 'Clear search',
              expanded: false,
              onPressed: () {
                _searchController.clear();
                state.setHomeSearchQuery('');
              },
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (stores.isNotEmpty) ...[
          EyebrowLabel('G-13 STORES (${stores.length})'),
          const SizedBox(height: 8),
          for (final store in stores)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                type: MaterialType.transparency,
                child: ListTile(
                  leading:
                      EmojiSquare(emoji: store.emoji, size: 42, fontSize: 20),
                  title: Text(store.name, style: AppTextStyles.cardTitle),
                  subtitle: Text(
                    '${store.etaMinutes} · ${store.discountBadge}',
                    style: AppTextStyles.bodySmall,
                  ),
                  trailing: const AppIcon(
                    AppIconKind.chevronRight,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  onTap: () => _openStore(store),
                ),
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (products.isNotEmpty) ...[
          EyebrowLabel('PACKAGED ESSENTIALS (${products.length})'),
          const SizedBox(height: 8),
          for (final product in products)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  EmojiSquare(emoji: product.emoji, size: 44, fontSize: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: AppTextStyles.cardTitle),
                        Text(
                          '${product.storeName} · ${formatPkr(product.price)}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () {
                      state.addToCart(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          margin: const EdgeInsets.fromLTRB(16, 0, 16, 102),
                          content: Text(
                            'Added ${product.name} (${formatPkr(product.price)})',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(44, 44),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('+ Add'),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
