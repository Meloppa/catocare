import 'package:flutter/material.dart';
import 'theme.dart';

/// Soft lavender "cloud" shapes behind the hero (same idea as the blue mockup).
class CloudBackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = C.lavenderSoft);

    final big = Path()
      ..moveTo(w * .42, 0)
      ..cubicTo(w * .38, h * .13, w * .55, h * .20, w * .70, h * .15)
      ..cubicTo(w * .86, h * .10, w * .86, h * .30, w, h * .34)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(big, Paint()..color = C.lavender);

    final small = Path()
      ..moveTo(w * .66, 0)
      ..cubicTo(w * .64, h * .08, w * .80, h * .12, w * .90, h * .08)
      ..cubicTo(w * .96, h * .06, w, h * .12, w, h * .14)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(small, Paint()..color = const Color(0xFFDDD0F0));

    // halo behind the cat
    final halo = Rect.fromCenter(center: Offset(w * .72, h * .68), width: w * .72, height: w * .61);
    canvas.drawOval(halo, Paint()..color = C.lavender);
    // left hump
    canvas.drawOval(Rect.fromLTRB(-w * .12, h * .62, w * .38, h * 1.05), Paint()..color = C.lavender);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cream wave in front of the cat's lower edge so it looks like it peeks over.
class CloudFrontPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final p = Path()
      ..moveTo(0, h - 40)
      ..cubicTo(w * .18, h - 70, w * .42, h - 30, w * .62, h - 26)
      ..cubicTo(w * .80, h - 22, w * .92, h - 30, w, h - 24)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(p, Paint()..color = C.cream);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
