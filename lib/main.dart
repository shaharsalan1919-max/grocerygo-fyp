import 'package:device_preview/device_preview.dart';
import 'package:device_preview/presets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/location_screen.dart';
import 'screens/main_shell.dart';
import 'state/grocery_go_state.dart';
import 'theme/app_theme.dart';

void main() {
  if (!kReleaseMode) {
    DevicePreviewBindingMixin.latchConfiguration(
      enabled: true,
      padding: const EdgeInsets.all(20),
      initialSimulation: DevicePresets.iPhone16ProMax.resolve().copyWith(
        targetPlatform: TargetPlatform.iOS,
      ),
    );
  }
  DevicePreview.enable(
    enabled: !kReleaseMode,
    padding: const EdgeInsets.all(20),
  );
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const GroceryGoApp());
}

class GroceryGoApp extends StatefulWidget {
  const GroceryGoApp({super.key, this.clock});

  /// Optional clock override used in tests to verify exact time-slot rules.
  final DateTime Function()? clock;

  @override
  State<GroceryGoApp> createState() => _GroceryGoAppState();
}

class _GroceryGoAppState extends State<GroceryGoApp> {
  late final GroceryGoState _state;

  @override
  void initState() {
    super.initState();
    _state = GroceryGoState(clock: widget.clock);
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GroceryGoScope(
      state: _state,
      child: MaterialApp(
        title: 'GroceryGo',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: AnimatedBuilder(
          animation: _state,
          builder: (context, _) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: _state.showLocationScreen
                  ? const LocationScreen(key: ValueKey('location'))
                  : const MainShell(key: ValueKey('main_shell')),
            );
          },
        ),
      ),
    );
  }
}
