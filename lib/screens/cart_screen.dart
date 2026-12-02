import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';
import 'checkout_screen.dart';
import 'compare_budget_screen.dart';

/// Cart screen with same-day 30-minute delivery time-slot selector
/// and navigation to the dedicated Checkout screen.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _openCheckout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CheckoutScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);

    if (state.isCartEmpty) {
      return _buildEmptyCart(context, state);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EyebrowLabel('YOUR BASKET'),
                    const SizedBox(height: 6),
                    Text(
                      '${state.cartItemCount} items ready',
                      style: AppTextStyles.screenTitle,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: state.clearCart,
                icon: const AppIcon(
                  AppIconKind.trash,
                  size: 17,
                  color: AppColors.textSecondary,
                ),
                label: const Text(
                  'Clear',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          _buildBudgetCard(context, state),
          const SizedBox(height: 14),

          // Cart items
          for (final item in state.cartItems) _buildCartItemCard(state, item),

          const SizedBox(height: 6),

          // Same-Day Delivery Time-Slot Selector (above bill summary & checkout CTA)
          _buildSlotSelector(state),

          const SizedBox(height: 14),

          // Bill Summary + Checkout CTA
          _buildBillSummary(context, state),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, GroceryGoState state) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AppIcon(
                state.isOverBudget ? AppIconKind.warning : AppIconKind.savings,
                size: 19,
                color:
                    state.isOverBudget ? AppColors.error : AppColors.successDeep,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.isOverBudget
                      ? 'Over ${formatPkr(state.weeklyBudget)} cap by ${formatPkr(state.cartTotal - state.weeklyBudget)}'
                      : 'Within your ${formatPkr(state.weeklyBudget)} weekly cap',
                  style: AppTextStyles.label,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CompareBudgetScreen(),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Compare',
                  style: TextStyle(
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
              minHeight: 7,
              backgroundColor: AppColors.surface,
              valueColor: AlwaysStoppedAnimation<Color>(
                state.isOverBudget ? AppColors.error : AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(GroceryGoState state, CartItem entry) {
    final product = entry.product;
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
          EmojiSquare(emoji: product.emoji, size: 48, fontSize: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTextStyles.cardTitle),
                Text(
                  '${product.storeName} · ${product.unit}',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  formatPkr(entry.lineTotal),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: entry.quantity == 1
                      ? 'Remove item'
                      : 'Decrease quantity',
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: () => state.decrementCartItem(product.id),
                  icon: AppIcon(
                    entry.quantity == 1
                        ? AppIconKind.trash
                        : AppIconKind.minus,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${entry.quantity}',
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

  /// Same-Day 30-Minute Delivery Time-Slot Selector Card.
  Widget _buildSlotSelector(GroceryGoState state) {
    final slots = state.availableSlots;
    final selectedSlot = state.selectedSlot;

    return Container(
      key: const Key('cart_slot_selector_card'),
      padding: const EdgeInsets.all(16),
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
              const IconSquare(
                icon: AppIconKind.clock,
                size: 40,
                iconSize: 20,
                radius: 12,
                backgroundColor: AppColors.primarySoft,
                iconColor: AppColors.primaryDeep,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Delivery Time Slot',
                      style: AppTextStyles.cardTitle,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Today only · 30-min intervals · Min 1 hr lead',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Late-night cutoff state (past 10:30 PM)
          if (slots.isEmpty)
            Container(
              key: const Key('slots_closed_banner'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warningSoft,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIcon(
                    AppIconKind.warning,
                    size: 20,
                    color: AppColors.warning,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Today's delivery slots have closed for the night. Ordering reopens tomorrow morning!",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warning,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            // Horizontal chips of today's 30-minute delivery windows
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var index = 0; index < slots.length; index++) ...[
                    if (index > 0) const SizedBox(width: 8),
                    _buildSlotChip(state, slots[index], index),
                  ],
                ],
              ),
            ),
            if (selectedSlot != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const AppIcon(
                    AppIconKind.checkCircle,
                    size: 15,
                    color: AppColors.successDeep,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Selected: Today, ${selectedSlot.label}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.successDeep,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSlotChip(
    GroceryGoState state,
    DeliveryTimeSlot slot,
    int index,
  ) {
    final isSelected = state.selectedSlot?.id == slot.id;
    return Material(
      color: isSelected ? AppColors.primary : AppColors.surfaceWarm,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        key: Key('time_slot_$index'),
        onTap: () => state.selectSlot(slot),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                slot.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
              if (slot.isEarliest) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withValues(alpha: 0.22)
                        : AppColors.successSoft,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    'Earliest',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : AppColors.successDeep,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillSummary(BuildContext context, GroceryGoState state) {
    final canCheckout = state.hasAvailableSlots && state.selectedSlot != null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          _billRow('Item Subtotal', formatPkr(state.cartSubtotal)),
          const SizedBox(height: 8),
          _billRow(
            'Delivery Fee (${state.selectedLocation.neighborhood})',
            state.deliveryFee == 0 ? 'FREE' : formatPkr(state.deliveryFee),
            valueColor: state.deliveryFee == 0 ? AppColors.successDeep : null,
          ),
          if (state.cartSavings > 0) ...[
            const SizedBox(height: 8),
            _billRow(
              'Store Comparison Savings',
              '-${formatPkr(state.cartSavings)}',
              valueColor: AppColors.successDeep,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.border),
          ),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Payable',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                formatPkr(state.cartTotal),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryPillButton(
            key: const Key('cart_checkout_button'),
            label: canCheckout
                ? 'Checkout · ${formatPkr(state.cartTotal)}'
                : 'Delivery slots closed for today',
            trailingIcon: canCheckout ? AppIconKind.arrowRight : null,
            onPressed: canCheckout ? () => _openCheckout(context) : null,
          ),
        ],
      ),
    );
  }

  Widget _billRow(String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCart(BuildContext context, GroceryGoState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EyebrowLabel('YOUR BASKET'),
          const SizedBox(height: 6),
          const Text(
            'Your basket\nis empty',
            style: AppTextStyles.screenTitle,
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore G-13 stores for packaged pantry & household essentials, or restock your saved shortcuts in 1 tap.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              children: [
                const EmojiSquare(
                  emoji: '🛒',
                  size: 76,
                  fontSize: 38,
                  radius: 24,
                  backgroundColor: AppColors.surfaceWarm,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Ready to stock your pantry?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Orders over Rs. 2,000 qualify for free same-day delivery across Sector G-13, Islamabad.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 22),
                PrimaryPillButton(
                  label: 'Start shopping',
                  trailingIcon: AppIconKind.store,
                  onPressed: () => state.setTab(1),
                ),
                const SizedBox(height: 10),
                SecondaryPillButton(
                  label: 'Use ${state.repeatCount} weekly repeat shortcuts',
                  icon: AppIconKind.repeats,
                  backgroundColor: AppColors.surfaceTint,
                  foregroundColor: AppColors.primaryDeep,
                  borderColor: AppColors.primary.withValues(alpha: 0.35),
                  onPressed: () => state.setTab(3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
