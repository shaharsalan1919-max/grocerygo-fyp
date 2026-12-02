import 'package:flutter/material.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';
import 'store_catalog_screen.dart';

class CompareBudgetScreen extends StatelessWidget {
  const CompareBudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final quotes = state.compareStores();
    final bestQuote = quotes.isNotEmpty ? quotes.first : null;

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
        title: const Text('Compare & Budget', style: AppTextStyles.sectionTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const EyebrowLabel('SMART BASKET COMPARISON · G-13'),
            const SizedBox(height: 6),
            const Text(
              'Save more on monthly\npantry stock-ups',
              style: AppTextStyles.screenTitle,
            ),
            const SizedBox(height: 8),
            Text(
              state.isCartEmpty
                  ? 'Comparing a standard Rs. 7,500 G-13 bundle (Cooking Oil 5L, Chakki Atta 10kg, Basmati Rice 5kg, Tapal Tea & Dishwash) across ${state.allStores.length} local stores.'
                  : 'Comparing your active ${state.cartItemCount}-item basket across ${state.allStores.length} verified stores in Sector G-13, Islamabad.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 18),

            // Weekly Budget Planner Card
            Container(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            EyebrowLabel('WEEKLY BUDGET CAP'),
                            SizedBox(height: 4),
                            Text('Spending target',
                                style: AppTextStyles.sectionTitle),
                          ],
                        ),
                      ),
                      Text(
                        '${formatPkr(state.weeklyBudget)}/wk',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.primarySoft,
                      thumbColor: AppColors.primary,
                    ),
                    child: Slider(
                      value: state.weeklyBudget,
                      min: 3000,
                      max: 50000,
                      divisions: 47,
                      label: formatPkr(state.weeklyBudget),
                      onChanged: state.setWeeklyBudget,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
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
                                style: AppTextStyles.label,
                              ),
                            ),
                            Text(
                              state.isOverBudget
                                  ? 'Over by ${formatPkr(state.cartTotal - state.weeklyBudget)}'
                                  : '${formatPkr(state.budgetRemaining)} left',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: state.isOverBudget
                                    ? AppColors.error
                                    : AppColors.successDeep,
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
                  const SizedBox(height: 8),
                  Material(
                    type: MaterialType.transparency,
                    child: SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.success,
                      title: const Text(
                        'Auto-suggest cheaper G-13 swaps',
                        style: AppTextStyles.label,
                      ),
                      subtitle: const Text(
                        'Alert me when another G-13 store prices my pantry list lower',
                        style: AppTextStyles.bodySmall,
                      ),
                      value: state.smartSwapEnabled,
                      onChanged: state.toggleSmartSwap,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (bestQuote != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    EmojiSquare(
                      emoji: bestQuote.storeEmoji,
                      size: 48,
                      fontSize: 24,
                      backgroundColor: AppColors.surface,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PillBadge(
                            label: 'BEST VALUE · SAVE ${bestQuote.savingsPercent}%',
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${bestQuote.storeName} is lowest at ${formatPkr(bestQuote.estimatedTotal)}',
                            style: AppTextStyles.cardTitle,
                          ),
                          Text(
                            'Saves ${formatPkr(bestQuote.savingsVsHighest)} compared to the highest G-13 basket.',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],

            const EyebrowLabel('G-13 STORE-BY-STORE BREAKDOWN'),
            const SizedBox(height: 10),

            for (final quote in quotes)
              _buildQuoteCard(context, state, quote),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard(
    BuildContext context,
    GroceryGoState state,
    dynamic quote,
  ) {
    final isPreferred = state.preferredValueStoreId == quote.storeId;
    final store = state.findStoreById(quote.storeId);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isPreferred ? AppColors.surfaceTint : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: isPreferred ? AppColors.primary : AppColors.border,
          width: isPreferred ? 1.6 : 1.1,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Row(
            children: [
              EmojiSquare(emoji: quote.storeEmoji, size: 46, fontSize: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            quote.storeName,
                            style: AppTextStyles.cardTitle,
                          ),
                        ),
                        Text(
                          formatPkr(quote.estimatedTotal),
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${quote.etaMinutes} · ${quote.distanceKm} km away',
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                        if (quote.savingsVsHighest > 0)
                          Text(
                            'Save ${formatPkr(quote.savingsVsHighest)}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.successDeep,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    state.selectPreferredValueStore(quote.storeId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Selected ${quote.storeName} as your value store',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    foregroundColor: isPreferred
                        ? AppColors.primaryDeep
                        : AppColors.textPrimary,
                    side: BorderSide(
                      color: isPreferred
                          ? AppColors.primary
                          : AppColors.borderStrong,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(isPreferred ? 'Selected store' : 'Pick this store'),
                ),
              ),
              const SizedBox(width: 10),
              if (store != null)
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => StoreCatalogScreen(store: store),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Shop catalog'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
