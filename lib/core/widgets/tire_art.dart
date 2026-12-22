import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A drawn tire. When [marking] is given (e.g. "205/55R16 91V") it is lettered on the sidewall,
/// the way the size appears on a real tire.
class TireArt extends StatelessWidget {
  const TireArt({super.key, this.size = 88, this.marking});
  final double size;
  final String? marking;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(size: Size.square(size), painter: _TirePainter(marking))));
}

class _TirePainter extends CustomPainter {
  _TirePainter(this.marking);
  final String? marking;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final fill = Paint()..isAntiAlias = true;

    // Tread blocks around the edge.
    final tread = Paint()
      ..color = const Color(0xFF10171D)
      ..strokeWidth = r * .1;
    canvas.drawCircle(c, r * .95, fill..color = const Color(0xFF10171D));
    const blocks = 44;
    for (var i = 0; i < blocks; i++) {
      final a = i * 2 * math.pi / blocks;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * r * .9, c + d * r, tread);
    }

    // Sidewall.
    canvas.drawCircle(c, r * .9, fill..color = const Color(0xFF2E3A44));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r * .012)
      ..color = const Color(0xFF465560);
    canvas.drawCircle(c, r * .85, line);
    canvas.drawCircle(c, r * .61, line);

    // Rim and five double spokes.
    canvas.drawCircle(c, r * .57, fill..color = const Color(0xFFC3CDD4));
    canvas.drawCircle(c, r * .51, fill..color = const Color(0xFF39454F));
    final spoke = Paint()
      ..color = const Color(0xFFDDE4E8)
      ..strokeWidth = r * .075
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      for (final off in const [-.13, .13]) {
        canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * r * .12,
          c + Offset(math.cos(a + off), math.sin(a + off)) * r * .52,
          spoke,
        );
      }
    }
    canvas.drawCircle(c, r * .16, fill..color = const Color(0xFFDDE4E8));
    canvas.drawCircle(c, r * .09, fill..color = Road.lane);

    if (marking != null && size.width >= 72) _letter(canvas, c, r, marking!);
  }

  void _letter(Canvas canvas, Offset c, double r, String text) {
    final radius = r * .73;
    final painters = [
      for (final ch in text.split(''))
        TextPainter(
          text: TextSpan(
            text: ch,
            style: TextStyle(fontFamily: 'Overpass', fontSize: r * .2, height: 1, fontWeight: FontWeight.w800, color: Road.lane),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    final gap = r * .018;
    final total = painters.fold<double>(0, (w, p) => w + p.width + gap) - gap;
    var angle = -total / radius / 2;
    for (final p in painters) {
      final half = p.width / radius / 2;
      angle += half;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(angle);
      p.paint(canvas, Offset(-p.width / 2, -radius - p.height / 2));
      canvas.restore();
      angle += half + gap / radius;
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(_TirePainter old) => old.marking != marking;
}
