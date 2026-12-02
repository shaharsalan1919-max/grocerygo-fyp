import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';

class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel(
    this.text, {
    super.key,
    this.color = AppColors.primaryDeep,
  });

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.eyebrow.copyWith(color: color),
    );
  }
}

class PillBadge extends StatelessWidget {
  const PillBadge({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor = AppColors.primarySoft,
    this.foregroundColor = AppColors.primaryDeep,
    this.uppercase = true,
  });

  final String label;
  final AppIconKind? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 13.5, color: foregroundColor),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              uppercase ? label.toUpperCase() : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: uppercase ? 0.9 : 0.1,
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class IconSquare extends StatelessWidget {
  const IconSquare({
    super.key,
    required this.icon,
    this.size = 44,
    this.iconSize = 22,
    this.backgroundColor = AppColors.primary,
    this.iconColor = Colors.white,
    this.radius = 14,
    this.borderColor,
    this.shadows,
  });

  final AppIconKind icon;
  final double size;
  final double iconSize;
  final Color backgroundColor;
  final Color iconColor;
  final double radius;
  final Color? borderColor;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
        boxShadow: shadows,
      ),
      alignment: Alignment.center,
      child: AppIcon(icon, size: iconSize, color: iconColor),
    );
  }
}

class EmojiSquare extends StatelessWidget {
  const EmojiSquare({
    super.key,
    required this.emoji,
    this.size = 46,
    this.fontSize = 22,
    this.backgroundColor = AppColors.surfaceWarm,
    this.radius = 14,
  });

  final String emoji;
  final double size;
  final double fontSize;
  final Color backgroundColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        emoji,
        style: TextStyle(fontSize: fontSize, height: 1.0),
      ),
    );
  }
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.showWordmark = true,
    this.size = 40,
    this.fontSize,
  });

  final bool showWordmark;
  final double size;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final textSize = fontSize ?? (size >= 38 ? 21.0 : 18.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconSquare(
          icon: AppIconKind.basket,
          size: size,
          iconSize: size * 0.56,
          radius: size * 0.30,
          backgroundColor: AppColors.primary,
          iconColor: Colors.white,
          shadows: const [
            BoxShadow(
              color: Color(0x38E84C22),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        if (showWordmark) ...[
          const SizedBox(width: 9),
          Flexible(
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: textSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                  height: 1.05,
                ),
                children: const [
                  TextSpan(
                    text: 'Grocery',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  TextSpan(
                    text: 'Go',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

/// Subtle GroceryGo brand footer tag for Profile, Checkout, and Order Confirmation.
class BrandFooterTag extends StatelessWidget {
  const BrandFooterTag({
    super.key,
    this.subtitle = 'Delivered in G-13, Islamabad',
  });

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconSquare(
              icon: AppIconKind.basket,
              size: 20,
              iconSize: 11,
              radius: 6,
              backgroundColor: AppColors.primary,
              iconColor: Colors.white,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Grocery',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const TextSpan(
                      text: 'Go',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                    TextSpan(text: ' • $subtitle'),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrimaryPillButton extends StatelessWidget {
  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expanded = true,
    this.backgroundColor = AppColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIconKind? icon;
  final AppIconKind? trailingIcon;
  final bool isLoading;
  final bool expanded;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final button = Material(
      color: enabled
          ? backgroundColor
          : backgroundColor.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50, minWidth: 48),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              boxShadow: enabled ? AppShadows.primaryGlow : null,
            ),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                else ...[
                  if (icon != null) ...[
                    AppIcon(icon!, size: 19, color: Colors.white),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    AppIcon(trailingIcon!, size: 18, color: Colors.white),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class SecondaryPillButton extends StatelessWidget {
  const SecondaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.isLoading = false,
    this.backgroundColor = AppColors.surface,
    this.foregroundColor = AppColors.textPrimary,
    this.borderColor = AppColors.borderStrong,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIconKind? icon;
  final Widget? leading;
  final bool isLoading;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final button = Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(foregroundColor),
                    ),
                  )
                else ...[
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 9),
                  ] else if (icon != null) ...[
                    AppIcon(icon!, size: 18, color: foregroundColor),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: foregroundColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class CoverageBanner extends StatelessWidget {
  const CoverageBanner({
    super.key,
    required this.status,
    this.isWaitlisted = false,
    this.onNotifyMe,
    this.onSwitchToG13,
  });

  final CoverageStatus status;
  final bool isWaitlisted;
  final VoidCallback? onNotifyMe;
  final VoidCallback? onSwitchToG13;

  @override
  Widget build(BuildContext context) {
    final bg = status.isCovered ? AppColors.successSoft : AppColors.warningSoft;
    final border = status.isCovered
        ? AppColors.success.withValues(alpha: 0.35)
        : AppColors.warning.withValues(alpha: 0.35);
    final accent = status.isCovered ? AppColors.successDeep : AppColors.warning;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(
                status.isCovered
                    ? AppIconKind.checkCircle
                    : AppIconKind.locationOff,
                color: accent,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.headline,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: accent,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      status.detail,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!status.isCovered) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: isWaitlisted ? null : onNotifyMe,
                  icon: AppIcon(
                    isWaitlisted ? AppIconKind.bellActive : AppIconKind.bell,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                  label: Text(isWaitlisted ? 'Waitlist joined' : 'Notify me'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    backgroundColor: AppColors.surface,
                    minimumSize: const Size(44, 44),
                    side: const BorderSide(color: AppColors.borderStrong),
                    shape: const StadiumBorder(),
                  ),
                ),
                FilledButton.icon(
                  onPressed: onSwitchToG13,
                  icon: const AppIcon(
                    AppIconKind.locationPin,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text('Switch back to G-13'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(44, 44),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive Sector G-13 Islamabad map preview with sub-sector labels & pins.
class G13MapPreview extends StatelessWidget {
  const G13MapPreview({
    super.key,
    required this.userX,
    required this.userY,
    this.height = 200,
    this.locationPillText,
    this.isCovered = true,
    this.stores = const [],
    this.selectedStoreId,
    this.onStorePinTap,
    this.onMapTap,
    this.showUserAsRoundedPin = true,
  });

  final double userX;
  final double userY;
  final double height;
  final String? locationPillText;
  final bool isCovered;
  final List<Store> stores;
  final String? selectedStoreId;
  final ValueChanged<Store>? onStorePinTap;
  final void Function(double nx, double ny)? onMapTap;
  final bool showUserAsRoundedPin;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.mapBase,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          return GestureDetector(
            onTapUp: onMapTap == null
                ? null
                : (details) {
                    final nx = (details.localPosition.dx / w).clamp(0.12, 0.88);
                    final ny = (details.localPosition.dy / h).clamp(0.16, 0.84);
                    onMapTap!(nx, ny);
                  },
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _G13MapPainter()),
                ),
                _mapWatermark('SRINAGAR HWY', left: 16, top: 8),
                _mapWatermark('G-13/1', left: 18, top: 34),
                _mapWatermark('G-13/2', right: 18, top: 42),
                _mapWatermark('G-13/3', left: 18, bottom: 52),
                _mapWatermark('G-13/4', right: 18, bottom: 52),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  left: (w * userX) - (showUserAsRoundedPin ? 24 : 14),
                  top: (h * userY) - (showUserAsRoundedPin ? 24 : 14),
                  child: showUserAsRoundedPin
                      ? _buildUserPin(isCovered)
                      : _buildUserDot(),
                ),
                for (final store in stores)
                  Positioned(
                    left: (w * store.mapX) - 22,
                    top: (h * store.mapY) - 22,
                    child: _StorePin(
                      store: store,
                      isSelected: store.id == selectedStoreId,
                      onTap: () => onStorePinTap?.call(store),
                    ),
                  ),
                if (locationPillText != null)
                  Positioned(
                    left: 12,
                    bottom: 12,
                    right: 12,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(color: AppColors.border),
                          boxShadow: AppShadows.card,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isCovered
                                    ? AppColors.success
                                    : AppColors.warning,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                locationPillText!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (onMapTap != null)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon(
                            AppIconKind.touch,
                            size: 13.5,
                            color: AppColors.primaryDeep,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Tap map to pin',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _mapWatermark(
    String label, {
    double? left,
    double? right,
    double? top,
    double? bottom,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
          color: AppColors.textMuted.withValues(alpha: 0.8),
        ),
      ),
    );
  }

  Widget _buildUserPin(bool covered) {
    final pinColor = covered ? AppColors.primary : AppColors.warning;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: pinColor.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
          ),
          IconSquare(
            icon: AppIconKind.locationPin,
            size: 34,
            iconSize: 20,
            radius: 11,
            backgroundColor: pinColor,
            iconColor: Colors.white,
            shadows: AppShadows.primaryGlow,
          ),
        ],
      ),
    );
  }

  Widget _buildUserDot() {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 13,
        height: 13,
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
        ),
      ),
    );
  }
}

class _StorePin extends StatelessWidget {
  const _StorePin({
    required this.store,
    required this.isSelected,
    required this.onTap,
  });

  final Store store;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: isSelected ? 1.12 : 1.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.textPrimary : AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 2.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x332C1608),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const AppIcon(
                  AppIconKind.store,
                  size: 19,
                  color: Colors.white,
                ),
              ),
              if (isSelected)
                Container(
                  margin: const EdgeInsets.only(top: 3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    store.shortName,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _G13MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = AppColors.mapPark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.16, size.width * 0.22,
            size.height * 0.26),
        const Radius.circular(16),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.66, size.height * 0.12, size.width * 0.25,
            size.height * 0.24),
        const Radius.circular(16),
      ),
      parkPaint,
    );

    final blockPaint = Paint()..color = const Color(0xFFECE0D4);
    for (final rect in [
      Rect.fromLTWH(size.width * 0.34, size.height * 0.18, size.width * 0.18,
          size.height * 0.18),
      Rect.fromLTWH(size.width * 0.14, size.height * 0.50, size.width * 0.22,
          size.height * 0.18),
      Rect.fromLTWH(size.width * 0.44, size.height * 0.48, size.width * 0.20,
          size.height * 0.18),
      Rect.fromLTWH(size.width * 0.70, size.height * 0.44, size.width * 0.22,
          size.height * 0.22),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        blockPaint,
      );
    }

    final gridRoad = Paint()
      ..color = AppColors.mapRoad.withValues(alpha: 0.88)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    for (final y in [0.22, 0.48, 0.72]) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * y),
        gridRoad,
      );
    }
    for (final x in [0.25, 0.50, 0.75]) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * x, size.height),
        gridRoad,
      );
    }

    // Srinagar Highway along the top edge
    final highway = Paint()
      ..color = AppColors.mapRoad
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height * 0.13),
      Offset(size.width, size.height * 0.13),
      highway,
    );

    // G-13 coverage ring
    final ring = Paint()
      ..color = AppColors.success.withValues(alpha: 0.22)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(
      Offset(size.width * 0.50, size.height * 0.48),
      size.shortestSide * 0.28,
      ring,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
