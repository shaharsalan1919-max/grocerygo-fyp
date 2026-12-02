import 'package:flutter/material.dart';
import '../screens/top_ranked_screen.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'common_widgets.dart';

/// Foodpanda-style 2-row top header bar:
/// Row 1: [ GroceryGo brand badge + wordmark ] + [ G-13 • ISLAMABAD ]
/// Row 2: [ 📍 G-13/2, Islamabad ▾ ] + [ 🏆 Top ] + [ 🔔 Notifications ].
class TopBar extends StatelessWidget {
  const TopBar({super.key});

  void _openNotifications(BuildContext context, GroceryGoState state) {
    state.markNotificationsRead();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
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
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          EyebrowLabel('GROCERYGO · G-13 UPDATES & DEALS'),
                          SizedBox(height: 4),
                          Text('Notifications',
                              style: AppTextStyles.sectionTitle),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close notifications',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const AppIcon(
                        AppIconKind.close,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...state.notifications.map(
                  (n) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EmojiSquare(emoji: n.emoji, size: 42, fontSize: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(n.title,
                                        style: AppTextStyles.label),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    n.timeAgo,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(n.body, style: AppTextStyles.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final unread = state.unreadNotifications;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brand row: GroceryGo logo + G-13 Islamabad badge
          const Row(
            children: [
              Expanded(
                child: BrandLogo(
                  key: Key('top_bar_brand_logo'),
                  size: 30,
                  fontSize: 18,
                ),
              ),
              SizedBox(width: 8),
              PillBadge(
                label: 'G-13 • ISLAMABAD',
                icon: AppIconKind.locationPin,
                backgroundColor: AppColors.successSoft,
                foregroundColor: AppColors.successDeep,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Delivery address + Top Ranked + Notifications row
          Row(
            children: [
          // Location pill
          Expanded(
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: InkWell(
                key: const Key('top_location_pill'),
                onTap: state.openLocationScreen,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const AppIcon(
                          AppIconKind.locationPin,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.selectedLocation.shortLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  height: 1.15,
                                ),
                              ),
                              Text(
                                state.selectedLocation.streetAddress,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textMuted,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        const AppIcon(
                          AppIconKind.chevronDown,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Top Ranked 1-tap button
          Material(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: InkWell(
              key: const Key('top_ranked_header_button'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TopRankedScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🏆', style: TextStyle(fontSize: 14)),
                      SizedBox(width: 5),
                      Text(
                        'Top',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Notifications bell
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: const Key('top_notifications_button'),
              onTap: () => _openNotifications(context, state),
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon(
                        AppIconKind.bell,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (unread > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
            ],
          ),
        ],
      ),
    );
  }
}
