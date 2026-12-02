import 'package:flutter/material.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';

/// Floating 5-tab bottom dock with raised orange Cart button in the center.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final currentIndex = state.activeTabIndex;
    final cartCount = state.cartItemCount;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: SizedBox(
          height: 84,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(color: AppColors.border, width: 1.1),
                  boxShadow: AppShadows.floatingNav,
                ),
                child: Row(
                  children: [
                    _buildTab('Home', AppIconKind.home, currentIndex == 0,
                        () => state.setTab(0)),
                    _buildTab('Stores', AppIconKind.store, currentIndex == 1,
                        () => state.setTab(1)),
                    const Expanded(child: SizedBox()),
                    _buildTab('Repeats', AppIconKind.repeats, currentIndex == 3,
                        () => state.setTab(3)),
                    _buildTab('Profile', AppIconKind.profile, currentIndex == 4,
                        () => state.setTab(4)),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: GestureDetector(
                  key: const Key('nav_cart_button'),
                  onTap: () => state.setTab(2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 4,
                              ),
                              boxShadow: AppShadows.primaryGlow,
                            ),
                            alignment: Alignment.center,
                            child: const AppIcon(
                              AppIconKind.cart,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
                          if (cartCount > 0)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                constraints: const BoxConstraints(minWidth: 20),
                                decoration: BoxDecoration(
                                  color: AppColors.textPrimary,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.6,
                                  ),
                                ),
                                child: Text(
                                  cartCount > 99 ? '99+' : '$cartCount',
                                  textAlign: TextAlign.center,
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
                      const SizedBox(height: 2),
                      Text(
                        'Cart',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: currentIndex == 2
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: currentIndex == 2
                              ? AppColors.primaryDeep
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(
    String label,
    AppIconKind icon,
    bool active,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 44),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(
                  icon,
                  size: 22,
                  color: active ? AppColors.primary : AppColors.textMuted,
                  strokeWidth: active ? 2.3 : 1.9,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? AppColors.primaryDeep : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
