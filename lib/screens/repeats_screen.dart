import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';

class RepeatsScreen extends StatelessWidget {
  const RepeatsScreen({super.key});

  void _openAddSheet(BuildContext context, GroceryGoState state) {
    if (state.repeatCount >= GroceryGoState.maxRepeatItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          margin: EdgeInsets.fromLTRB(16, 0, 16, 102),
          content: Text('You reached the 30-item repeat shortcut limit.'),
        ),
      );
      return;
    }

    final nameController = TextEditingController();
    final unitController = TextEditingController(text: '1 pack');
    final priceController = TextEditingController(text: '350');
    var frequency = RepeatFrequency.weekly;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                16,
                22,
                MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderStrong,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const EyebrowLabel('NEW SHORTCUT'),
                  const SizedBox(height: 6),
                  const Text(
                    'Add a packaged staple',
                    style: AppTextStyles.sectionTitle,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Item name (e.g. Cooking Oil 1L)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: unitController,
                          decoration: const InputDecoration(
                            hintText: 'Size (e.g. 1 L / 2 kg)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            prefixText: 'Rs. ',
                            hintText: '540',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Replenish frequency', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RepeatFrequency.values.map((freq) {
                      final active = freq == frequency;
                      return ChoiceChip(
                        label: Text(freq.label),
                        selected: active,
                        onSelected: (_) => setModalState(() => frequency = freq),
                        selectedColor: AppColors.primarySoft,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: active ? AppColors.primary : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: active
                              ? AppColors.primaryDeep
                              : AppColors.textPrimary,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        showCheckmark: false,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  PrimaryPillButton(
                    label: 'Save shortcut',
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      final price =
                          double.tryParse(priceController.text.trim()) ?? 350.0;
                      state.addRepeatShortcut(
                        name: name,
                        unit: unitController.text,
                        price: price,
                        frequency: frequency,
                      );
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final repeats = state.repeatItems;
    final ratio =
        (state.repeatCount / GroceryGoState.maxRepeatItems).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EyebrowLabel('YOUR SHORTCUTS'),
                    SizedBox(height: 6),
                    Text('Repeat items', style: AppTextStyles.screenTitle),
                    SizedBox(height: 6),
                    Text(
                      'Keep your monthly oil, atta, rice, tea & cleaning essentials ready in 1 tap.',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () => _openAddSheet(context, state),
                  borderRadius: BorderRadius.circular(14),
                  child: const IconSquare(
                    icon: AppIconKind.plus,
                    size: 46,
                    iconSize: 21,
                    radius: 14,
                    backgroundColor: Colors.transparent,
                    iconColor: AppColors.primaryDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Capacity & Bulk Add Card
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
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${state.repeatCount} of ${GroceryGoState.maxRepeatItems} max',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const PillBadge(
                            label: 'SMART REFILL',
                            backgroundColor: AppColors.successSoft,
                            foregroundColor: AppColors.successDeep,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${formatPkr(state.repeatEstimatedTotal)} est.',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 7,
                    backgroundColor: AppColors.surfaceWarm,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryPillButton(
                  label: 'Add all to cart',
                  icon: AppIconKind.cart,
                  onPressed: repeats.isEmpty
                      ? null
                      : () {
                          final added = state.addAllRepeatsToCart();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 102),
                              content:
                                  Text('Added $added repeat items to basket'),
                              action: SnackBarAction(
                                label: 'View cart',
                                textColor: AppColors.primarySoft,
                                onPressed: () => state.setTab(2),
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          for (final repeat in repeats)
            _buildRepeatCard(context, state, repeat),
        ],
      ),
    );
  }

  Widget _buildRepeatCard(
    BuildContext context,
    GroceryGoState state,
    RepeatItem repeat,
  ) {
    final product = repeat.product;
    final inCartQty = state.quantityInCart(product.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Row(
            children: [
              EmojiSquare(emoji: product.emoji, size: 46, fontSize: 23),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: AppTextStyles.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      '${product.unit} · ${product.storeName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatPkr(product.price),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (inCartQty > 0)
                    Text(
                      '$inCartQty in cart',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.successDeep,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<RepeatFrequency>(
                    value: repeat.frequency,
                    isDense: true,
                    icon: const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: AppIcon(
                        AppIconKind.chevronDown,
                        size: 15,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDeep,
                    ),
                    items: RepeatFrequency.values.map((freq) {
                      return DropdownMenuItem<RepeatFrequency>(
                        value: freq,
                        child: Text(freq.label),
                      );
                    }).toList(),
                    onChanged: (newFreq) {
                      if (newFreq != null) {
                        state.updateRepeatFrequency(product.id, newFreq);
                      }
                    },
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Remove shortcut',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: () => state.removeRepeatItem(product.id),
                icon: const AppIcon(
                  AppIconKind.close,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 4),
              FilledButton.icon(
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
                icon: const AppIcon(
                  AppIconKind.plus,
                  size: 14,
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
              ),
            ],
          ),
        ],
      ),
    );
  }
}
