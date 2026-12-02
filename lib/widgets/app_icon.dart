import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Complete set of crisp, geometric vector icons rendered via [CustomPaint].
/// Never depends on external MaterialIcons or CupertinoIcons web fonts,
/// permanently eliminating `[X]` tofu boxes on every browser and OS.
enum AppIconKind {
  home,
  store,
  cart,
  repeats,
  profile,
  locationPin,
  locationOff,
  chevronDown,
  chevronRight,
  arrowLeft,
  arrowRight,
  sliders,
  bell,
  bellActive,
  search,
  close,
  check,
  checkCircle,
  gps,
  plus,
  minus,
  trash,
  star,
  clock,
  compare,
  savings,
  warning,
  shieldCheck,
  info,
  touch,
  mail,
  lock,
  eye,
  eyeOff,
  logout,
  box,
  bolt,
  basket,
  trophy,
  flame,
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.kind, {
    super.key,
    this.size = 20,
    this.color = const Color(0xFF1C1815),
    this.strokeWidth,
    this.semanticLabel,
  });

  final AppIconKind kind;
  final double size;
  final Color color;
  final double? strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AppIconPainter(
          kind: kind,
          color: color,
          strokeWidth: strokeWidth ?? (size * 0.095).clamp(1.6, 2.5),
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(label: semanticLabel, child: icon);
    }
    return icon;
  }
}

class _AppIconPainter extends CustomPainter {
  const _AppIconPainter({
    required this.kind,
    required this.color,
    required this.strokeWidth,
  });

  final AppIconKind kind;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (kind) {
      case AppIconKind.home:
        final roof = Path()
          ..moveTo(s * 0.14, s * 0.46)
          ..lineTo(s * 0.50, s * 0.15)
          ..lineTo(s * 0.86, s * 0.46);
        canvas.drawPath(roof, stroke);
        final body = Path()
          ..moveTo(s * 0.24, s * 0.42)
          ..lineTo(s * 0.24, s * 0.84)
          ..lineTo(s * 0.76, s * 0.84)
          ..lineTo(s * 0.76, s * 0.42);
        canvas.drawPath(body, stroke);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.42, s * 0.58, s * 0.16, s * 0.26),
            Radius.circular(s * 0.04),
          ),
          stroke,
        );

      case AppIconKind.store:
        final awning = Path()
          ..moveTo(s * 0.14, s * 0.36)
          ..lineTo(s * 0.22, s * 0.16)
          ..lineTo(s * 0.78, s * 0.16)
          ..lineTo(s * 0.86, s * 0.36)
          ..close();
        canvas.drawPath(awning, stroke);
        canvas.drawLine(
          Offset(s * 0.14, s * 0.36),
          Offset(s * 0.86, s * 0.36),
          stroke,
        );
        final walls = Path()
          ..moveTo(s * 0.20, s * 0.38)
          ..lineTo(s * 0.20, s * 0.84)
          ..lineTo(s * 0.80, s * 0.84)
          ..lineTo(s * 0.80, s * 0.38);
        canvas.drawPath(walls, stroke);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.38, s * 0.56, s * 0.24, s * 0.28),
            Radius.circular(s * 0.04),
          ),
          stroke,
        );

      case AppIconKind.cart:
        final cartPath = Path()
          ..moveTo(s * 0.12, s * 0.22)
          ..lineTo(s * 0.26, s * 0.22)
          ..lineTo(s * 0.35, s * 0.64)
          ..lineTo(s * 0.78, s * 0.64)
          ..lineTo(s * 0.86, s * 0.32)
          ..lineTo(s * 0.29, s * 0.32);
        canvas.drawPath(cartPath, stroke);
        canvas.drawCircle(Offset(s * 0.40, s * 0.80), s * 0.065, fill);
        canvas.drawCircle(Offset(s * 0.72, s * 0.80), s * 0.065, fill);

      case AppIconKind.basket:
        final top = Path()
          ..moveTo(s * 0.14, s * 0.42)
          ..lineTo(s * 0.86, s * 0.42)
          ..lineTo(s * 0.78, s * 0.82)
          ..lineTo(s * 0.22, s * 0.82)
          ..close();
        canvas.drawPath(top, stroke);
        canvas.drawLine(
          Offset(s * 0.32, s * 0.42),
          Offset(s * 0.44, s * 0.18),
          stroke,
        );
        canvas.drawLine(
          Offset(s * 0.68, s * 0.42),
          Offset(s * 0.56, s * 0.18),
          stroke,
        );
        canvas.drawLine(
          Offset(s * 0.40, s * 0.54),
          Offset(s * 0.42, s * 0.70),
          stroke,
        );
        canvas.drawLine(
          Offset(s * 0.60, s * 0.54),
          Offset(s * 0.58, s * 0.70),
          stroke,
        );

      case AppIconKind.repeats:
        final topArc = Path()
          ..moveTo(s * 0.22, s * 0.44)
          ..lineTo(s * 0.22, s * 0.32)
          ..quadraticBezierTo(s * 0.22, s * 0.24, s * 0.32, s * 0.24)
          ..lineTo(s * 0.78, s * 0.24);
        canvas.drawPath(topArc, stroke);
        final topHead = Path()
          ..moveTo(s * 0.66, s * 0.14)
          ..lineTo(s * 0.80, s * 0.24)
          ..lineTo(s * 0.66, s * 0.34);
        canvas.drawPath(topHead, stroke);
        final botArc = Path()
          ..moveTo(s * 0.78, s * 0.56)
          ..lineTo(s * 0.78, s * 0.68)
          ..quadraticBezierTo(s * 0.78, s * 0.76, s * 0.68, s * 0.76)
          ..lineTo(s * 0.22, s * 0.76);
        canvas.drawPath(botArc, stroke);
        final botHead = Path()
          ..moveTo(s * 0.34, s * 0.66)
          ..lineTo(s * 0.20, s * 0.76)
          ..lineTo(s * 0.34, s * 0.86);
        canvas.drawPath(botHead, stroke);

      case AppIconKind.profile:
        canvas.drawCircle(Offset(s * 0.50, s * 0.31), s * 0.16, stroke);
        final shoulders = Path()
          ..moveTo(s * 0.18, s * 0.84)
          ..quadraticBezierTo(s * 0.22, s * 0.58, s * 0.50, s * 0.58)
          ..quadraticBezierTo(s * 0.78, s * 0.58, s * 0.82, s * 0.84);
        canvas.drawPath(shoulders, stroke);

      case AppIconKind.locationPin:
        final pin = Path()
          ..moveTo(s * 0.50, s * 0.88)
          ..cubicTo(s * 0.22, s * 0.60, s * 0.20, s * 0.42, s * 0.20, s * 0.38)
          ..arcToPoint(
            Offset(s * 0.80, s * 0.38),
            radius: Radius.circular(s * 0.30),
          )
          ..cubicTo(s * 0.80, s * 0.42, s * 0.78, s * 0.60, s * 0.50, s * 0.88)
          ..close();
        canvas.drawPath(pin, stroke);
        canvas.drawCircle(Offset(s * 0.50, s * 0.38), s * 0.10, fill);

      case AppIconKind.locationOff:
        final pin = Path()
          ..moveTo(s * 0.50, s * 0.86)
          ..cubicTo(s * 0.24, s * 0.60, s * 0.22, s * 0.42, s * 0.22, s * 0.38)
          ..arcToPoint(
            Offset(s * 0.78, s * 0.38),
            radius: Radius.circular(s * 0.28),
          )
          ..cubicTo(s * 0.78, s * 0.42, s * 0.76, s * 0.60, s * 0.50, s * 0.86);
        canvas.drawPath(pin, stroke);
        canvas.drawLine(
          Offset(s * 0.16, s * 0.16),
          Offset(s * 0.84, s * 0.84),
          stroke,
        );

      case AppIconKind.chevronDown:
        final path = Path()
          ..moveTo(s * 0.24, s * 0.38)
          ..lineTo(s * 0.50, s * 0.64)
          ..lineTo(s * 0.76, s * 0.38);
        canvas.drawPath(path, stroke);

      case AppIconKind.chevronRight:
        final path = Path()
          ..moveTo(s * 0.38, s * 0.24)
          ..lineTo(s * 0.64, s * 0.50)
          ..lineTo(s * 0.38, s * 0.76);
        canvas.drawPath(path, stroke);

      case AppIconKind.arrowLeft:
        canvas.drawLine(
          Offset(s * 0.80, s * 0.50),
          Offset(s * 0.22, s * 0.50),
          stroke,
        );
        final head = Path()
          ..moveTo(s * 0.46, s * 0.24)
          ..lineTo(s * 0.20, s * 0.50)
          ..lineTo(s * 0.46, s * 0.76);
        canvas.drawPath(head, stroke);

      case AppIconKind.arrowRight:
        canvas.drawLine(
          Offset(s * 0.20, s * 0.50),
          Offset(s * 0.78, s * 0.50),
          stroke,
        );
        final head = Path()
          ..moveTo(s * 0.54, s * 0.24)
          ..lineTo(s * 0.80, s * 0.50)
          ..lineTo(s * 0.54, s * 0.76);
        canvas.drawPath(head, stroke);

      case AppIconKind.sliders:
        canvas.drawLine(
            Offset(s * 0.16, s * 0.28), Offset(s * 0.84, s * 0.28), stroke);
        canvas.drawLine(
            Offset(s * 0.16, s * 0.50), Offset(s * 0.84, s * 0.50), stroke);
        canvas.drawLine(
            Offset(s * 0.16, s * 0.72), Offset(s * 0.84, s * 0.72), stroke);
        canvas.drawCircle(Offset(s * 0.34, s * 0.28), s * 0.08, fill);
        canvas.drawCircle(Offset(s * 0.66, s * 0.50), s * 0.08, fill);
        canvas.drawCircle(Offset(s * 0.42, s * 0.72), s * 0.08, fill);

      case AppIconKind.bell:
      case AppIconKind.bellActive:
        final bell = Path()
          ..moveTo(s * 0.22, s * 0.68)
          ..lineTo(s * 0.78, s * 0.68)
          ..lineTo(s * 0.72, s * 0.56)
          ..lineTo(s * 0.72, s * 0.42)
          ..arcToPoint(
            Offset(s * 0.28, s * 0.42),
            radius: Radius.circular(s * 0.22),
            clockwise: false,
          )
          ..lineTo(s * 0.28, s * 0.56)
          ..close();
        canvas.drawPath(bell, stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(s * 0.50, s * 0.74),
            width: s * 0.22,
            height: s * 0.18,
          ),
          0,
          math.pi,
          false,
          stroke,
        );
        if (kind == AppIconKind.bellActive) {
          canvas.drawCircle(Offset(s * 0.76, s * 0.22), s * 0.075, fill);
        }

      case AppIconKind.search:
        canvas.drawCircle(Offset(s * 0.44, s * 0.44), s * 0.26, stroke);
        canvas.drawLine(
          Offset(s * 0.64, s * 0.64),
          Offset(s * 0.84, s * 0.84),
          stroke,
        );

      case AppIconKind.close:
        canvas.drawLine(
          Offset(s * 0.24, s * 0.24),
          Offset(s * 0.76, s * 0.76),
          stroke,
        );
        canvas.drawLine(
          Offset(s * 0.76, s * 0.24),
          Offset(s * 0.24, s * 0.76),
          stroke,
        );

      case AppIconKind.check:
        final path = Path()
          ..moveTo(s * 0.20, s * 0.52)
          ..lineTo(s * 0.42, s * 0.74)
          ..lineTo(s * 0.82, s * 0.28);
        canvas.drawPath(path, stroke);

      case AppIconKind.checkCircle:
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.36, stroke);
        final path = Path()
          ..moveTo(s * 0.33, s * 0.51)
          ..lineTo(s * 0.45, s * 0.63)
          ..lineTo(s * 0.68, s * 0.38);
        canvas.drawPath(path, stroke);

      case AppIconKind.gps:
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.24, stroke);
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.08, fill);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.12), Offset(s * 0.50, s * 0.24), stroke);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.76), Offset(s * 0.50, s * 0.88), stroke);
        canvas.drawLine(
            Offset(s * 0.12, s * 0.50), Offset(s * 0.24, s * 0.50), stroke);
        canvas.drawLine(
            Offset(s * 0.76, s * 0.50), Offset(s * 0.88, s * 0.50), stroke);

      case AppIconKind.plus:
        canvas.drawLine(
            Offset(s * 0.50, s * 0.22), Offset(s * 0.50, s * 0.78), stroke);
        canvas.drawLine(
            Offset(s * 0.22, s * 0.50), Offset(s * 0.78, s * 0.50), stroke);

      case AppIconKind.minus:
        canvas.drawLine(
            Offset(s * 0.22, s * 0.50), Offset(s * 0.78, s * 0.50), stroke);

      case AppIconKind.trash:
        canvas.drawLine(
            Offset(s * 0.18, s * 0.28), Offset(s * 0.82, s * 0.28), stroke);
        canvas.drawLine(
            Offset(s * 0.38, s * 0.18), Offset(s * 0.62, s * 0.18), stroke);
        final bin = Path()
          ..moveTo(s * 0.26, s * 0.28)
          ..lineTo(s * 0.31, s * 0.82)
          ..lineTo(s * 0.69, s * 0.82)
          ..lineTo(s * 0.74, s * 0.28);
        canvas.drawPath(bin, stroke);
        canvas.drawLine(
            Offset(s * 0.43, s * 0.42), Offset(s * 0.43, s * 0.70), stroke);
        canvas.drawLine(
            Offset(s * 0.57, s * 0.42), Offset(s * 0.57, s * 0.70), stroke);

      case AppIconKind.star:
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final radius = i.isEven ? s * 0.38 : s * 0.17;
          final angle = (i * math.pi / 5) - (math.pi / 2);
          final x = s * 0.50 + radius * math.cos(angle);
          final y = s * 0.52 + radius * math.sin(angle);
          if (i == 0) {
            star.moveTo(x, y);
          } else {
            star.lineTo(x, y);
          }
        }
        star.close();
        canvas.drawPath(star, fill);

      case AppIconKind.clock:
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.36, stroke);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.30), Offset(s * 0.50, s * 0.50), stroke);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.50), Offset(s * 0.66, s * 0.60), stroke);

      case AppIconKind.compare:
        canvas.drawLine(
            Offset(s * 0.18, s * 0.34), Offset(s * 0.80, s * 0.34), stroke);
        final h1 = Path()
          ..moveTo(s * 0.64, s * 0.18)
          ..lineTo(s * 0.82, s * 0.34)
          ..lineTo(s * 0.64, s * 0.50);
        canvas.drawPath(h1, stroke);
        canvas.drawLine(
            Offset(s * 0.82, s * 0.66), Offset(s * 0.20, s * 0.66), stroke);
        final h2 = Path()
          ..moveTo(s * 0.36, s * 0.50)
          ..lineTo(s * 0.18, s * 0.66)
          ..lineTo(s * 0.36, s * 0.82);
        canvas.drawPath(h2, stroke);

      case AppIconKind.savings:
        final tag = Path()
          ..moveTo(s * 0.20, s * 0.20)
          ..lineTo(s * 0.52, s * 0.20)
          ..lineTo(s * 0.84, s * 0.52)
          ..lineTo(s * 0.52, s * 0.84)
          ..lineTo(s * 0.20, s * 0.52)
          ..close();
        canvas.drawPath(tag, stroke);
        canvas.drawCircle(Offset(s * 0.36, s * 0.36), s * 0.06, fill);

      case AppIconKind.warning:
        final tri = Path()
          ..moveTo(s * 0.50, s * 0.16)
          ..lineTo(s * 0.86, s * 0.82)
          ..lineTo(s * 0.14, s * 0.82)
          ..close();
        canvas.drawPath(tri, stroke);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.42), Offset(s * 0.50, s * 0.60), stroke);
        canvas.drawCircle(Offset(s * 0.50, s * 0.71), s * 0.045, fill);

      case AppIconKind.shieldCheck:
        final shield = Path()
          ..moveTo(s * 0.50, s * 0.14)
          ..lineTo(s * 0.80, s * 0.26)
          ..lineTo(s * 0.80, s * 0.52)
          ..quadraticBezierTo(s * 0.80, s * 0.74, s * 0.50, s * 0.86)
          ..quadraticBezierTo(s * 0.20, s * 0.74, s * 0.20, s * 0.52)
          ..lineTo(s * 0.20, s * 0.26)
          ..close();
        canvas.drawPath(shield, stroke);
        final chk = Path()
          ..moveTo(s * 0.36, s * 0.50)
          ..lineTo(s * 0.46, s * 0.60)
          ..lineTo(s * 0.65, s * 0.40);
        canvas.drawPath(chk, stroke);

      case AppIconKind.info:
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.36, stroke);
        canvas.drawCircle(Offset(s * 0.50, s * 0.34), s * 0.045, fill);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.47), Offset(s * 0.50, s * 0.68), stroke);

      case AppIconKind.touch:
        canvas.drawCircle(Offset(s * 0.50, s * 0.42), s * 0.14, stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(s * 0.50, s * 0.42),
            width: s * 0.56,
            height: s * 0.56,
          ),
          math.pi * 1.1,
          math.pi * 0.8,
          false,
          stroke,
        );
        canvas.drawLine(
            Offset(s * 0.50, s * 0.56), Offset(s * 0.50, s * 0.84), stroke);

      case AppIconKind.mail:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.14, s * 0.24, s * 0.72, s * 0.52),
            Radius.circular(s * 0.09),
          ),
          stroke,
        );
        final flap = Path()
          ..moveTo(s * 0.18, s * 0.30)
          ..lineTo(s * 0.50, s * 0.54)
          ..lineTo(s * 0.82, s * 0.30);
        canvas.drawPath(flap, stroke);

      case AppIconKind.lock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.22, s * 0.44, s * 0.56, s * 0.40),
            Radius.circular(s * 0.09),
          ),
          stroke,
        );
        canvas.drawArc(
          Rect.fromLTWH(s * 0.32, s * 0.18, s * 0.36, s * 0.44),
          math.pi,
          math.pi,
          false,
          stroke,
        );

      case AppIconKind.eye:
        final eye = Path()
          ..moveTo(s * 0.12, s * 0.50)
          ..quadraticBezierTo(s * 0.50, s * 0.16, s * 0.88, s * 0.50)
          ..quadraticBezierTo(s * 0.50, s * 0.84, s * 0.12, s * 0.50);
        canvas.drawPath(eye, stroke);
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.11, fill);

      case AppIconKind.eyeOff:
        final eye = Path()
          ..moveTo(s * 0.14, s * 0.50)
          ..quadraticBezierTo(s * 0.50, s * 0.20, s * 0.86, s * 0.50)
          ..quadraticBezierTo(s * 0.50, s * 0.80, s * 0.14, s * 0.50);
        canvas.drawPath(eye, stroke);
        canvas.drawLine(
            Offset(s * 0.18, s * 0.18), Offset(s * 0.82, s * 0.82), stroke);

      case AppIconKind.logout:
        final door = Path()
          ..moveTo(s * 0.48, s * 0.18)
          ..lineTo(s * 0.22, s * 0.18)
          ..lineTo(s * 0.22, s * 0.82)
          ..lineTo(s * 0.48, s * 0.82);
        canvas.drawPath(door, stroke);
        canvas.drawLine(
            Offset(s * 0.42, s * 0.50), Offset(s * 0.82, s * 0.50), stroke);
        final head = Path()
          ..moveTo(s * 0.66, s * 0.32)
          ..lineTo(s * 0.84, s * 0.50)
          ..lineTo(s * 0.66, s * 0.68);
        canvas.drawPath(head, stroke);

      case AppIconKind.box:
        final top = Path()
          ..moveTo(s * 0.50, s * 0.14)
          ..lineTo(s * 0.84, s * 0.32)
          ..lineTo(s * 0.50, s * 0.50)
          ..lineTo(s * 0.16, s * 0.32)
          ..close();
        canvas.drawPath(top, stroke);
        final sides = Path()
          ..moveTo(s * 0.16, s * 0.32)
          ..lineTo(s * 0.16, s * 0.68)
          ..lineTo(s * 0.50, s * 0.86)
          ..lineTo(s * 0.84, s * 0.68)
          ..lineTo(s * 0.84, s * 0.32);
        canvas.drawPath(sides, stroke);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.50), Offset(s * 0.50, s * 0.86), stroke);

      case AppIconKind.bolt:
        final bolt = Path()
          ..moveTo(s * 0.56, s * 0.14)
          ..lineTo(s * 0.24, s * 0.54)
          ..lineTo(s * 0.48, s * 0.54)
          ..lineTo(s * 0.42, s * 0.86)
          ..lineTo(s * 0.76, s * 0.44)
          ..lineTo(s * 0.52, s * 0.44)
          ..close();
        canvas.drawPath(bolt, fill);

      case AppIconKind.trophy:
        final cup = Path()
          ..moveTo(s * 0.28, s * 0.18)
          ..lineTo(s * 0.72, s * 0.18)
          ..lineTo(s * 0.68, s * 0.48)
          ..quadraticBezierTo(s * 0.66, s * 0.64, s * 0.50, s * 0.64)
          ..quadraticBezierTo(s * 0.34, s * 0.64, s * 0.32, s * 0.48)
          ..close();
        canvas.drawPath(cup, stroke);
        final leftHandle = Path()
          ..moveTo(s * 0.29, s * 0.24)
          ..quadraticBezierTo(s * 0.14, s * 0.26, s * 0.18, s * 0.42)
          ..quadraticBezierTo(s * 0.20, s * 0.50, s * 0.32, s * 0.50);
        canvas.drawPath(leftHandle, stroke);
        final rightHandle = Path()
          ..moveTo(s * 0.71, s * 0.24)
          ..quadraticBezierTo(s * 0.86, s * 0.26, s * 0.82, s * 0.42)
          ..quadraticBezierTo(s * 0.80, s * 0.50, s * 0.68, s * 0.50);
        canvas.drawPath(rightHandle, stroke);
        canvas.drawLine(
            Offset(s * 0.50, s * 0.64), Offset(s * 0.50, s * 0.80), stroke);
        canvas.drawLine(
            Offset(s * 0.32, s * 0.82), Offset(s * 0.68, s * 0.82), stroke);

      case AppIconKind.flame:
        final outer = Path()
          ..moveTo(s * 0.52, s * 0.12)
          ..cubicTo(s * 0.76, s * 0.32, s * 0.82, s * 0.54, s * 0.76, s * 0.70)
          ..quadraticBezierTo(s * 0.68, s * 0.88, s * 0.50, s * 0.88)
          ..quadraticBezierTo(s * 0.30, s * 0.88, s * 0.24, s * 0.68)
          ..cubicTo(s * 0.18, s * 0.50, s * 0.34, s * 0.36, s * 0.38, s * 0.26)
          ..quadraticBezierTo(s * 0.44, s * 0.38, s * 0.52, s * 0.12)
          ..close();
        canvas.drawPath(outer, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _AppIconPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
