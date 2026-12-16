import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/certichain_logo.dart';

/// Printed passes, drawn at the available resolution without a bitmap or network.
class WelcomeIllustration extends StatelessWidget {
  const WelcomeIllustration({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Credenciales digitales con el sello de CertiChain',
    image: true,
    child: const RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 360 / 292,
        child: CustomPaint(painter: _Passes()),
      ),
    ),
  );
}

class _Passes extends CustomPainter {
  const _Passes();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360);
    canvas.translate(180, 147);
    _pass(canvas, const Offset(12, -35), .20, const Color(0xFFA8DFC7), false);
    _pass(
      canvas,
      const Offset(-8, 24),
      -.135,
      AppColors.brandPrimaryDark,
      true,
    );
  }

  void _pass(
    Canvas canvas,
    Offset offset,
    double turn,
    Color color,
    bool front,
  ) {
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.rotate(turn);
    canvas.translate(-142, -89);
    const area = Rect.fromLTWH(0, 0, 284, 178);
    final shape = RRect.fromRectAndRadius(area, const Radius.circular(16));
    canvas.drawShadow(
      Path()..addRRect(shape),
      const Color(0x66082F26),
      front ? 9 : 4,
      false,
    );
    canvas.drawRRect(shape, Paint()..color = color);
    canvas.clipRRect(shape);
    final foil = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFDCB46D),
          Color(0xFFFFF1C0),
          Color(0xFFD8B57A),
          Color(0xFFFFE5AA),
        ],
        stops: [0, .3, .64, 1],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(area);
    final line = Paint()
      ..color = front ? const Color(0x4079C9A6) : const Color(0x5D39795B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65;
    for (var i = 0; i < 52; i++) {
      final k = i * 2.7;
      canvas.drawPath(
        Path()
          ..moveTo(0, 150 + k)
          ..cubicTo(95, 150 - k * .6, 152 + k, -85 + k, 305, 15 + k * 1.3),
        line,
      );
    }
    canvas.drawRRect(shape.deflate(7), line..strokeWidth = 1);
    canvas.save();
    canvas.translate(19, 20);
    canvas.scale(.6);
    drawMark(canvas, front ? AppColors.foil : AppColors.brandPrimaryDark);
    canvas.restore();
    if (front) {
      canvas.save();
      canvas.translate(208, 95);
      canvas.scale(1.23);
      canvas.drawCircle(Offset.zero, 41, Paint()..color = color);
      drawSeal(canvas, AppColors.foil);
      canvas.restore();
      final text = TextPainter(
        text: TextSpan(
          text: 'CertiChain',
          style: TextStyle(
            fontFamily: 'Lora',
            fontSize: 24,
            letterSpacing: -.8,
            foreground: foil,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, const Offset(21, 78));
      text.dispose();
      for (final (y, width) in [(125.0, 95.0), (134.0, 68.0), (143.0, 82.0)]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(23, y, width, 2),
            const Radius.circular(1),
          ),
          foil,
        );
      }
    } else {
      canvas.save();
      canvas.translate(246, 36);
      canvas.scale(.44);
      drawSeal(canvas, AppColors.brandPrimary);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Passes oldDelegate) => false;
}
