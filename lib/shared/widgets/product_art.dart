import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'fx.dart';

enum ProductKind { cowMilk, buffaloMilk, curd, paneer, ghee, butter }

ProductKind productKind(String name) {
  final n = name.toLowerCase();
  if (n.contains('buffalo')) return ProductKind.buffaloMilk;
  if (n.contains('curd')) return ProductKind.curd;
  if (n.contains('paneer')) return ProductKind.paneer;
  if (n.contains('ghee')) return ProductKind.ghee;
  if (n.contains('butter')) return ProductKind.butter;
  return ProductKind.cowMilk;
}

Color _accent(ProductKind k) {
  switch (k) {
    case ProductKind.cowMilk:
      return const Color(0xFF2563EB);
    case ProductKind.buffaloMilk:
      return const Color(0xFF7C3AED);
    case ProductKind.curd:
      return const Color(0xFFDB2777);
    case ProductKind.paneer:
      return const Color(0xFFD97706);
    case ProductKind.ghee:
      return const Color(0xFFEA580C);
    case ProductKind.butter:
      return const Color(0xFFCA8A04);
  }
}

/// A picture for a product: a soft tinted tile with a small illustration drawn in code
/// (bottle, tub, cheese block, jar, butter), so there are no image files to load or ship.
class ProductArt extends StatelessWidget {
  const ProductArt({super.key, required this.name, this.size = 56});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final kind = productKind(name);
    final accent = _accent(kind);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.17),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [accent.withAlpha(dark ? 70 : 38), accent.withAlpha(dark ? 36 : 14)]),
        border: Border.all(color: accent.withAlpha(dark ? 70 : 40)),
      ),
      child: CustomPaint(painter: _ProductPainter(kind, accent, context.colors.surface)),
    );
  }
}

class _ProductPainter extends CustomPainter {
  _ProductPainter(this.kind, this.accent, this.surface);
  final ProductKind kind;
  final Color accent;
  final Color surface;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final fill = Paint()..color = accent;
    final light = Paint()..color = Colors.white.withAlpha(235);
    RRect rr(double x, double y, double ww, double hh, double r) => RRect.fromRectAndRadius(Rect.fromLTWH(x, y, ww, hh), Radius.circular(r));

    switch (kind) {
      case ProductKind.cowMilk:
      case ProductKind.buffaloMilk:
        canvas.save();
        canvas.translate(w * 0.17, 0);
        BottlePainter(cap: accent, shadow: false).paint(canvas, Size(w * 0.66, h));
        canvas.restore();
        break;
      case ProductKind.curd:
        final tub = Path()
          ..moveTo(w * 0.04, h * 0.28)
          ..lineTo(w * 0.96, h * 0.28)
          ..lineTo(w * 0.84, h * 0.94)
          ..lineTo(w * 0.16, h * 0.94)
          ..close();
        canvas.drawPath(tub, light);
        canvas.drawRRect(rr(0, h * 0.14, w, h * 0.17, 5), fill);
        canvas.drawRRect(rr(w * 0.24, h * 0.52, w * 0.52, h * 0.22, 6), Paint()..color = accent.withAlpha(60));
        canvas.drawCircle(Offset(w / 2, h * 0.63), w * 0.07, fill);
        break;
      case ProductKind.paneer:
        canvas.drawRRect(rr(w * 0.02, h * 0.42, w * 0.56, h * 0.5, 7), light);
        canvas.drawRRect(rr(w * 0.40, h * 0.18, w * 0.56, h * 0.5, 7), Paint()..color = const Color(0xFFFFF7ED));
        canvas.drawRRect(rr(w * 0.02, h * 0.42, w * 0.56, h * 0.5, 7), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = accent);
        canvas.drawRRect(rr(w * 0.40, h * 0.18, w * 0.56, h * 0.5, 7), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = accent);
        canvas.drawCircle(Offset(w * 0.22, h * 0.6), 2.2, fill);
        canvas.drawCircle(Offset(w * 0.4, h * 0.78), 2.2, fill);
        canvas.drawCircle(Offset(w * 0.66, h * 0.36), 2.2, fill);
        break;
      case ProductKind.ghee:
        canvas.drawRRect(rr(w * 0.14, h * 0.06, w * 0.72, h * 0.16, 5), fill);
        canvas.drawRRect(rr(w * 0.06, h * 0.2, w * 0.88, h * 0.76, 14), Paint()..color = const Color(0xFFFFE9A8));
        canvas.drawRRect(rr(w * 0.06, h * 0.2, w * 0.88, h * 0.76, 14), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = accent);
        canvas.drawRRect(rr(w * 0.22, h * 0.42, w * 0.56, h * 0.28, 6), Paint()..color = Colors.white.withAlpha(200));
        canvas.drawCircle(Offset(w / 2, h * 0.56), w * 0.07, fill);
        break;
      case ProductKind.butter:
        canvas.drawRRect(rr(w * 0.02, h * 0.34, w * 0.96, h * 0.52, 8), Paint()..color = const Color(0xFFFDE68A));
        canvas.drawRRect(rr(w * 0.02, h * 0.34, w * 0.96, h * 0.2, 8), Paint()..color = const Color(0xFFFEF3C7));
        canvas.drawRRect(rr(w * 0.02, h * 0.34, w * 0.96, h * 0.52, 8), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = accent);
        canvas.drawRRect(rr(w * 0.58, h * 0.34, w * 0.4, h * 0.52, 8), Paint()..color = accent.withAlpha(150));
        break;
    }
  }

  @override
  bool shouldRepaint(_ProductPainter old) => old.kind != kind || old.accent != accent;
}

/// A square icon tile for non-product things (menu rows, empty states).
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.color, this.size = 44});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color.withAlpha(Theme.of(context).brightness == Brightness.dark ? 50 : 30), borderRadius: BorderRadius.circular(size * 0.32)),
        child: Icon(icon, color: color, size: size * 0.5),
      );
}
