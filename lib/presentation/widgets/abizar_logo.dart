import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Geometric ABIZAR DEV studio emblem matching the top-left AppBar logo.
class AbizarLogo extends StatelessWidget {
  final double size;

  const AbizarLogo({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AbizarLogoPainter(),
      ),
    );
  }
}

class _AbizarLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Right yellow half-hexagon
    final yellowPaint = Paint()
      ..color = AppColors.accentYellow
      ..style = PaintingStyle.fill;
    final rightPath = Path()
      ..moveTo(w * 0.52, h * 0.06)
      ..lineTo(w * 0.92, h * 0.28)
      ..lineTo(w * 0.92, h * 0.72)
      ..lineTo(w * 0.52, h * 0.94)
      ..close();
    canvas.drawPath(rightPath, yellowPaint);

    // Left deep purple half-hexagon
    final purplePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    final leftPath = Path()
      ..moveTo(w * 0.48, h * 0.14)
      ..lineTo(w * 0.12, h * 0.32)
      ..lineTo(w * 0.12, h * 0.68)
      ..lineTo(w * 0.48, h * 0.86)
      ..close();
    canvas.drawPath(leftPath, purplePaint);

    // Center white dot accent
    final dotPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.44, h * 0.5), w * 0.08, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
