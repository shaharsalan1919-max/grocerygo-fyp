import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';

/// Foodpanda-style Checkout Screen:
/// 1. Delivery Location, Note / Landmark, Change button & Selected Time Slot
/// 2. Pakistani Payment Methods (COD, EasyPaisa / JazzCash, Debit / Credit Card)
/// 3. Final Bill & Place Order CTA with 1s loading state + Order Confirmed dialog
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _isPlacingOrder = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = GroceryGoScope.of(context);
      _noteController.text = state.deliveryNote;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder(GroceryGoState state) async {
    setState(() => _isPlacingOrder = true);
    state.setDeliveryNote(_noteController.text);

    // Brief realistic confirmation delay
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    final order = state.placeOrder();
    setState(() => _isPlacingOrder = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.xl),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IconSquare(
                icon: AppIconKind.check,
                size: 62,
                iconSize: 30,
                radius: 20,
                backgroundColor: AppColors.successSoft,
                iconColor: AppColors.successDeep,
              ),
              const SizedBox(height: 16),
              const EyebrowLabel('ORDER CONFIRMED', color: AppColors.successDeep),
              const SizedBox(height: 6),
              const Text(
                'GroceryGo order placed!',
                textAlign: TextAlign.center,
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 12),

              // Confirmed Time Slot Pill
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      'Delivering today between ${order.slotLabel}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      order.address,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall,
                    ),
                    if (order.deliveryNote.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Note: ${order.deliveryNote}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Payment: ${order.paymentMethod.title} · ${formatPkr(order.totalAmount)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              if (order.savingsAmount > 0) ...[
                const SizedBox(height: 12),
                PillBadge(
                  label: 'YOU SAVED ${formatPkr(order.savingsAmount)}',
                  backgroundColor: AppColors.successSoft,
                  foregroundColor: AppColors.successDeep,
                ),
              ],

              const SizedBox(height: 14),
              const BrandFooterTag(key: Key('order_confirmed_brand_footer')),

              const SizedBox(height: 18),
              PrimaryPillButton(
                key: const Key('order_confirmed_home_button'),
                label: 'Back to Home',
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  state.setTab(0);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final selectedSlot = state.selectedSlot;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Back to Cart',
          onPressed: _isPlacingOrder ? null : () => Navigator.of(context).pop(),
          icon: const AppIcon(
            AppIconKind.arrowLeft,
            size: 21,
            color: AppColors.textPrimary,
          ),
        ),
        title: const Text('Checkout', style: AppTextStyles.sectionTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          children: [
            _buildDeliveryCard(context, state, selectedSlot),
            const SizedBox(height: 16),
            _buildPaymentSection(state),
            const SizedBox(height: 16),
            _buildBillCard(state),
            const SizedBox(height: 18),
            const BrandFooterTag(key: Key('checkout_brand_footer')),
          ],
        ),
      ),
    );
  }

  /// Section 1: Delivery Address, Landmark Note & Selected Time Slot
  Widget _buildDeliveryCard(
    BuildContext context,
    GroceryGoState state,
    DeliveryTimeSlot? slot,
  ) {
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
              const IconSquare(
                icon: AppIconKind.locationPin,
                size: 42,
                iconSize: 20,
                radius: 12,
                backgroundColor: AppColors.primarySoft,
                iconColor: AppColors.primaryDeep,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EyebrowLabel('DELIVERY ADDRESS'),
                    const SizedBox(height: 3),
                    Text(
                      state.selectedLocation.fullAddress,
                      style: AppTextStyles.cardTitle,
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('checkout_change_address_button'),
                onPressed: _isPlacingOrder
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        state.openLocationScreen();
                      },
                child: const Text(
                  'Change',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Selected Delivery Time Slot Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const AppIcon(
                  AppIconKind.clock,
                  size: 18,
                  color: AppColors.successDeep,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    slot != null
                        ? 'Today · ${slot.label}'
                        : 'Select a slot in Cart',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.successDeep,
                    ),
                  ),
                ),
                if (slot?.isEarliest == true)
                  const PillBadge(
                    label: 'EARLIEST',
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Delivery Note / Landmark (Optional)',
            style: AppTextStyles.label,
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('checkout_delivery_note_input'),
            controller: _noteController,
            onChanged: state.setDeliveryNote,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'e.g. Near G-13/1 Masjid, ring bell',
            ),
          ),
        ],
      ),
    );
  }

  /// Section 2: Pakistani Payment Method Selector
  Widget _buildPaymentSection(GroceryGoState state) {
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
          const EyebrowLabel('PAYMENT METHOD'),
          const SizedBox(height: 4),
          const Text('How would you like to pay?',
              style: AppTextStyles.sectionTitle),
          const SizedBox(height: 14),
          for (final method in PaymentMethod.values)
            _buildPaymentOption(
              method: method,
              selected: state.paymentMethod == method,
              onTap: _isPlacingOrder
                  ? null
                  : () => state.setPaymentMethod(method),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required PaymentMethod method,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? AppColors.surfaceTint : AppColors.background,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: InkWell(
          key: Key('payment_${method.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.6 : 1.1,
              ),
            ),
            child: Row(
              children: [
                EmojiSquare(
                  emoji: method.emoji,
                  size: 42,
                  fontSize: 21,
                  backgroundColor: AppColors.surface,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(method.title, style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      Text(method.subtitle, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Clean custom radio indicator (no icon font dependency)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          selected ? AppColors.primary : AppColors.borderStrong,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: selected
                      ? Container(
                          width: 11,
                          height: 11,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Section 3: Final Bill Breakdown & Place Order Button
  Widget _buildBillCard(GroceryGoState state) {
    final canPlace = state.hasAvailableSlots &&
        state.selectedSlot != null &&
        !state.isCartEmpty;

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
          const EyebrowLabel('ORDER SUMMARY'),
          const SizedBox(height: 12),
          _billRow(
            'Item Subtotal (${state.cartItemCount} items)',
            formatPkr(state.cartSubtotal),
          ),
          const SizedBox(height: 8),
          _billRow(
            'Delivery Fee',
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
          const SizedBox(height: 18),
          PrimaryPillButton(
            key: const Key('place_order_button'),
            label: _isPlacingOrder
                ? 'Placing your order...'
                : 'Place Order · ${formatPkr(state.cartTotal)}',
            isLoading: _isPlacingOrder,
            trailingIcon: AppIconKind.checkCircle,
            onPressed: canPlace ? () => _handlePlaceOrder(state) : null,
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
}
