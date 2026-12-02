import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/grocery_go_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/common_widgets.dart';

/// Location-first entry screen exclusively for Sector G-13, Islamabad.
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  late DeliveryLocation _draftLocation;
  late TextEditingController _addressController;
  bool _isLocating = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = GroceryGoScope.of(context);
      _draftLocation = state.selectedLocation;
      _addressController =
          TextEditingController(text: state.selectedLocation.streetAddress);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _pickPreset(DeliveryLocation preset) {
    setState(() {
      _draftLocation = preset;
      _addressController.text = preset.streetAddress;
    });
  }

  void _onAddressTyped(String text) {
    final lower = text.trim().toLowerCase();
    final state = GroceryGoScope.of(context);

    DeliveryLocation? matched;
    for (final preset in state.presetLocations) {
      if (lower.contains(preset.neighborhood.toLowerCase())) {
        matched = preset;
        break;
      }
    }

    setState(() {
      _draftLocation = matched != null
          ? matched.copyWith(streetAddress: text)
          : _draftLocation.copyWith(streetAddress: text, isServiceable: true);
    });
  }

  Future<void> _detectGps() async {
    setState(() => _isLocating = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    final g13Default = GroceryGoScope.of(context).presetLocations.first;
    setState(() {
      _isLocating = false;
      _draftLocation = g13Default;
      _addressController.text = g13Default.streetAddress;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'GPS located: ${g13Default.streetAddress} (${g13Default.coordinatesLabel})',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onMapTap(double nx, double ny) {
    final presets = GroceryGoScope.of(context).presetLocations;
    var nearest = presets.first;
    var bestDist = double.infinity;

    for (final preset in presets) {
      final dx = preset.mapX - nx;
      final dy = preset.mapY - ny;
      final dist = (dx * dx) + (dy * dy);
      if (dist < bestDist) {
        bestDist = dist;
        nearest = preset;
      }
    }

    setState(() {
      _draftLocation = nearest.copyWith(mapX: nx, mapY: ny);
      _addressController.text = nearest.streetAddress;
    });
  }

  void _confirm() {
    final street = _addressController.text.trim();
    final confirmed = _draftLocation.copyWith(
      streetAddress: street.isEmpty ? _draftLocation.streetAddress : street,
    );
    GroceryGoScope.of(context).confirmLocation(confirmed);
  }

  @override
  Widget build(BuildContext context) {
    final state = GroceryGoScope.of(context);
    final coverage = state.checkCoverage(_draftLocation);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (state.returningFromHome) ...[
                    Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: state.closeLocationScreen,
                        borderRadius: BorderRadius.circular(14),
                        child: const IconSquare(
                          icon: AppIconKind.arrowLeft,
                          size: 44,
                          iconSize: 20,
                          radius: 14,
                          backgroundColor: Colors.transparent,
                          iconColor: AppColors.textPrimary,
                          borderColor: AppColors.border,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  const Expanded(
                    child: BrandLogo(
                      key: Key('location_brand_logo'),
                      size: 40,
                      fontSize: 21,
                    ),
                  ),
                  const PillBadge(
                    label: 'G-13 • ISLAMABAD',
                    icon: AppIconKind.locationPin,
                    backgroundColor: AppColors.successSoft,
                    foregroundColor: AppColors.successDeep,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const EyebrowLabel('GROCERYGO · SECTOR G-13 DELIVERY'),
              const SizedBox(height: 6),
              const Text(
                'Where in G-13 should\nwe deliver today?',
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: 8),
              const Text(
                'Welcome to GroceryGo — browse packaged pantry & household staples in PKR right away, no login needed.',
                style: AppTextStyles.body,
              ),

              const SizedBox(height: 16),

              CoverageBanner(
                status: coverage,
                isWaitlisted: state.isAreaWaitlisted(coverage.areaName),
                onNotifyMe: () {
                  state.joinWaitlist(coverage.areaName);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Added ${coverage.areaName} to our Islamabad expansion waitlist!',
                      ),
                    ),
                  );
                },
                onSwitchToG13: () => _pickPreset(state.presetLocations.first),
              ),

              const SizedBox(height: 16),

              G13MapPreview(
                userX: _draftLocation.mapX,
                userY: _draftLocation.mapY,
                height: 195,
                isCovered: coverage.isCovered,
                locationPillText: coverage.isCovered
                    ? '${_draftLocation.neighborhood}, Islamabad · ${_draftLocation.coordinatesLabel}'
                    : 'Outside Sector G-13 (${coverage.areaName})',
                onMapTap: _onMapTap,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'House, Street & Sub-Sector',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('location_address_input'),
                      controller: _addressController,
                      onChanged: _onAddressTyped,
                      decoration: InputDecoration(
                        hintText: 'e.g. House 14, Street 22, G-13/2, Islamabad',
                        helperText:
                            'Tip: Typing F-6, G-11, DHA, or Bahria checks expansion availability',
                        helperStyle: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Padding(
                          padding: EdgeInsets.all(13),
                          child: AppIcon(
                            AppIconKind.locationPin,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        suffixIcon: _addressController.text.isEmpty
                            ? null
                            : IconButton(
                                key: const Key('location_clear_button'),
                                tooltip: 'Clear address',
                                onPressed: () {
                                  _addressController.clear();
                                  _onAddressTyped('');
                                },
                                icon: const AppIcon(
                                  AppIconKind.close,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 14),
                    const Text(
                      'Sector G-13 Sub-Sectors & Landmarks',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: state.presetLocations.map((preset) {
                        final selected = coverage.isCovered &&
                            preset.neighborhood == _draftLocation.neighborhood;
                        return ChoiceChip(
                          label: Text(preset.neighborhood),
                          selected: selected,
                          onSelected: (_) => _pickPreset(preset),
                          selectedColor: AppColors.primarySoft,
                          backgroundColor: AppColors.surfaceWarm,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: selected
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

                    const SizedBox(height: 14),

                    SecondaryPillButton(
                      key: const Key('use_gps_button'),
                      label: _isLocating
                          ? 'Pinning GPS in G-13, Islamabad...'
                          : 'Use my current location',
                      icon: AppIconKind.gps,
                      isLoading: _isLocating,
                      backgroundColor: AppColors.surfaceTint,
                      foregroundColor: AppColors.primaryDeep,
                      borderColor: AppColors.primary.withValues(alpha: 0.35),
                      onPressed: _detectGps,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              PrimaryPillButton(
                key: const Key('confirm_location_button'),
                label: coverage.isCovered
                    ? 'Confirm location · ${coverage.areaName}'
                    : 'Switch back to Sector G-13 to shop',
                trailingIcon:
                    coverage.isCovered ? AppIconKind.checkCircle : null,
                onPressed: coverage.isCovered ? _confirm : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
