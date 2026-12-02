import 'package:flutter/material.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../utils/currency_helper.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';
import 'auth_screen.dart';
import 'compare_budget_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _openAuth(BuildContext context, {bool signUp = false}) async {
    final signedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AuthScreen(startInSignUp: signUp),
      ),
    );
    if (signedIn == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          margin: EdgeInsets.fromLTRB(16, 0, 16, 102),
          content:
              Text('Signed in — your repeat shortcuts and budget are synced!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final isGuest = state.isGuest;
    final profile = state.profile;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EyebrowLabel('YOUR PROFILE'),
          const SizedBox(height: 6),
          Text(
            isGuest ? 'Guest shopper' : profile.fullName,
            style: AppTextStyles.screenTitle,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.card,
            ),
            child: isGuest
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          IconSquare(
                            icon: AppIconKind.profile,
                            size: 52,
                            iconSize: 24,
                            radius: 16,
                            backgroundColor: AppColors.surfaceWarm,
                            iconColor: AppColors.primaryDeep,
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Browsing as Guest',
                                  style: AppTextStyles.sectionTitle,
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Sign in to GroceryGo anytime to save G-13 addresses, order history, and repeat pantry staples.',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryPillButton(
                              key: const Key('profile_sign_in_button'),
                              label: 'Sign in',
                              onPressed: () => _openAuth(context),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SecondaryPillButton(
                              key: const Key('profile_sign_up_button'),
                              label: 'Sign up',
                              backgroundColor: AppColors.surfaceTint,
                              foregroundColor: AppColors.primaryDeep,
                              borderColor:
                                  AppColors.primary.withValues(alpha: 0.35),
                              onPressed: () => _openAuth(context, signUp: true),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: AppShadows.primaryGlow,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          profile.initials,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile.fullName,
                                style: AppTextStyles.sectionTitle),
                            const SizedBox(height: 2),
                            Text(profile.email, style: AppTextStyles.bodySmall),
                            const SizedBox(height: 6),
                            const PillBadge(
                              label: 'GROCERYGO G-13 MEMBER',
                              backgroundColor: AppColors.successSoft,
                              foregroundColor: AppColors.successDeep,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _metricTile(
                '${state.repeatCount}/${GroceryGoState.maxRepeatItems}',
                'Repeats',
              ),
              const SizedBox(width: 10),
              _metricTile(formatPkr(state.weeklyBudget), 'Weekly cap'),
              const SizedBox(width: 10),
              _metricTile('${state.allStores.length}', 'G-13 stores'),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.card,
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: const IconSquare(
                      icon: AppIconKind.locationPin,
                      size: 42,
                      iconSize: 20,
                      radius: 12,
                      backgroundColor: AppColors.primarySoft,
                      iconColor: AppColors.primaryDeep,
                    ),
                    title: const Text(
                      'Delivery location',
                      style: AppTextStyles.cardTitle,
                    ),
                    subtitle: Text(
                      state.selectedLocation.fullAddress,
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: const AppIcon(
                      AppIconKind.chevronRight,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    onTap: state.openLocationScreen,
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: const IconSquare(
                      icon: AppIconKind.compare,
                      size: 42,
                      iconSize: 20,
                      radius: 12,
                      backgroundColor: AppColors.successSoft,
                      iconColor: AppColors.successDeep,
                    ),
                    title: const Text(
                      'Smart basket comparison',
                      style: AppTextStyles.cardTitle,
                    ),
                    subtitle: const Text(
                      'Compare G-13 store prices & weekly PKR cap',
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: const AppIcon(
                      AppIconKind.chevronRight,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CompareBudgetScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Weekly pantry budget',
                                style: AppTextStyles.cardTitle,
                              ),
                            ),
                            Text(
                              formatPkr(state.weeklyBudget),
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ],
                        ),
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
                            onChanged: state.setWeeklyBudget,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!isGuest) ...[
            const SizedBox(height: 18),
            SecondaryPillButton(
              label: 'Sign out to guest mode',
              icon: AppIconKind.logout,
              foregroundColor: AppColors.primaryDeep,
              borderColor: AppColors.primary.withValues(alpha: 0.35),
              backgroundColor: AppColors.surfaceTint,
              onPressed: state.signOutToGuest,
            ),
          ],
          const SizedBox(height: 20),
          const BrandFooterTag(key: Key('profile_brand_footer')),
        ],
      ),
    );
  }

  Widget _metricTile(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                  color: AppColors.primaryDeep,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
