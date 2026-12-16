import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class CertiChainLogo extends StatelessWidget {
  const CertiChainLogo({
    super.key,
    this.size = 56,
    this.color = AppColors.brandPrimary,
  });
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Logotipo de CertiChain',
    image: true,
    child: CustomPaint(size: Size.square(size), painter: _Mark(color)),
  );
}

class BrandSignature extends StatelessWidget {
  const BrandSignature({this.compact = false, super.key});
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(child: CertiChainLogo(size: compact ? 30 : 37)),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          'CertiChain',
          style: AppTypography.h2.copyWith(
            fontSize: compact ? 19 : 23,
            color: AppColors.ink,
          ),
        ),
      ),
    ],
  );
}

class _Mark extends CustomPainter {
  const _Mark(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    drawMark(canvas, color);
  }

  @override
  bool shouldRepaint(_Mark oldDelegate) => oldDelegate.color != color;
}

/// Two open arcs and a folded end, shared by the wordmark and the printed seal.
void drawMark(Canvas canvas, Color color) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6;
  for (final radius in [19.0, 10.0]) {
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(24, 24), radius: radius),
      math.pi * .22,
      math.pi * 1.56,
      false,
      paint,
    );
  }
  paint.style = PaintingStyle.fill;
  canvas.drawPath(
    Path()
      ..moveTo(21, 24)
      ..lineTo(28, 17)
      ..lineTo(36, 17)
      ..lineTo(29, 24)
      ..lineTo(36, 31)
      ..lineTo(28, 31)
      ..close(),
    paint,
  );
}

class Seal extends StatelessWidget {
  const Seal({required this.size, this.color = AppColors.foil, super.key});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _SealPainter(color)),
  );
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 100);
    drawSeal(canvas, color);
  }

  @override
  bool shouldRepaint(_SealPainter oldDelegate) => oldDelegate.color != color;
}

void drawSeal(Canvas canvas, Color color) {
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = .74;
  canvas.save();
  for (var i = 0; i < 36; i++) {
    canvas.drawOval(const Rect.fromLTRB(-8, -49, 8, -23), line);
    canvas.rotate(math.pi / 18);
  }
  canvas.drawCircle(Offset.zero, 22, line..strokeWidth = 1.3);
  canvas.drawCircle(Offset.zero, 19.5, line..strokeWidth = .45);
  canvas.scale(.62);
  canvas.translate(-24, -24);
  drawMark(canvas, color);
  canvas.restore();
}

/// Security engraving clipped to the printed edge, independent of user data.
class Engraving extends CustomPainter {
  const Engraving({this.color = const Color(0x4478C7A7)});
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = .62;
    final w = size.width, h = size.height;
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < 29; i++) {
      final t = i / 28;
      canvas.drawPath(
        Path()
          ..moveTo(w * (.24 + .52 * t), h)
          ..cubicTo(
            w * (.97 - .48 * t),
            h * (1.07 - .43 * t),
            w * (.72 + .35 * t),
            h * (.15 + .75 * t),
            w,
            h * (.04 + .75 * t),
          ),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(Engraving oldDelegate) => oldDelegate.color != color;
}
