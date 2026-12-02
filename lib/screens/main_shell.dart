import 'package:flutter/material.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/top_bar.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'repeats_screen.dart';
import 'stores_screen.dart';

/// Main shell keeping the top bar, 5 bottom tabs, and tab scroll positions intact.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<Widget> _tabs = [
    HomeScreen(),
    StoresScreen(),
    CartScreen(),
    RepeatsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                const TopBar(),
                Expanded(
                  child: IndexedStack(
                    index: state.activeTabIndex,
                    children: _tabs,
                  ),
                ),
              ],
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BottomNavBar(),
            ),
          ],
        ),
      ),
    );
  }
}
