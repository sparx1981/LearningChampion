import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'players.dart';
import 'theme.dart';

class Kit {
  const Kit(this.name, this.main, this.trim);

  final String name;
  final Color main, trim;
}

const kits = [
  Kit('Red', Color(0xFFE53935), Colors.white),
  Kit('Blue', Color(0xFF1E63D6), Colors.white),
  Kit('Sky', Color(0xFF5BC8F5), Color(0xFF12275C)),
  Kit('Green', Color(0xFF1F9D55), Color(0xFFFFE066)),
  Kit('Gold', Color(0xFFFFC107), Color(0xFF151515)),
  Kit('Purple', Color(0xFF7E3FF2), Color(0xFFFFD54F)),
  Kit('Black', Color(0xFF1B1B1F), Color(0xFFFF4D6D)),
  Kit('Claret', Color(0xFF7A1F3D), Color(0xFF8FD3F4)),
];

/// A football shirt with a squad number.
class Shirt extends StatelessWidget {
  const Shirt({super.key, required this.kit, this.number, this.size = 56});

  final Kit kit;
  final int? number;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ShirtPainter(kit, number));
}

class _ShirtPainter extends CustomPainter {
  _ShirtPainter(this.kit, this.number);

  final Kit kit;
  final int? number;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Path shape(List<(double, double)> points) => Path()
      ..addPolygon([for (final (x, y) in points) Offset(x * s, y * s)], true);
    final shirt = shape([
      (.32, .08), (.42, .08), (.5, .18), (.58, .08), (.68, .08), (.98, .28), //
      (.86, .48), (.76, .42), (.76, .94), (.24, .94), (.24, .42), (.14, .48),
      (.02, .28),
    ]);
    canvas.drawShadow(shirt, Colors.black, 4, false);
    canvas.drawPath(shirt, Paint()..color = kit.main);
    final trim = Paint()..color = kit.trim;
    canvas.drawPath(
      shape([(.02, .28), (.09, .235), (.21, .435), (.14, .48)]),
      trim,
    );
    canvas.drawPath(
      shape([(.98, .28), (.91, .235), (.79, .435), (.86, .48)]),
      trim,
    );
    canvas.drawPath(
      shape([
        (.37, .08),
        (.42, .08),
        (.5, .18),
        (.58, .08),
        (.63, .08),
        (.5, .25),
      ]),
      trim,
    );
    canvas.drawPath(
      shirt,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .025
        ..color = Colors.black54,
    );
    if (number == null) return;
    final text = TextPainter(
      text: TextSpan(
        text: '$number',
        style: TextStyle(
          fontFamily: displayFont,
          fontSize: s * .36,
          color: kit.trim,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset((s - text.width) / 2, s * .42));
    text.dispose();
  }

  @override
  bool shouldRepaint(_ShirtPainter old) =>
      old.kit != kit || old.number != number;
}

/// A collectable card: bronze, silver or gold by rating.
class PlayerCard extends StatelessWidget {
  const PlayerCard({
    super.key,
    required this.player,
    required this.kit,
    this.width = 104,
  });

  final Player player;
  final Kit kit;
  final double width;

  static List<Color> foil(int rating) => rating >= 80
      ? const [Color(0xFFFFF3B0), Color(0xFFFFC83D), Color(0xFFC98A00)]
      : rating >= 65
      ? const [Color(0xFFFFFFFF), Color(0xFFCBD5E1), Color(0xFF8494AC)]
      : const [Color(0xFFF4C9A0), Color(0xFFC98653), Color(0xFF8A5530)];

  @override
  Widget build(BuildContext context) {
    final u = width / 104;
    final style = TextStyle(
      fontFamily: displayFont,
      color: ink,
      fontSize: 15 * u,
    );
    return Semantics(
      label:
          '${player.name}, ${player.position.label}, rating ${player.rating}',
      excludeSemantics: true,
      child: Container(
        width: width,
        height: 140 * u,
        padding: EdgeInsets.all(6 * u),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(14 * u),
            bottom: Radius.circular(30 * u),
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: foil(player.rating),
          ),
          border: Border.all(color: Colors.white70, width: 2 * u),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${player.rating}',
                  style: style.copyWith(fontSize: 22 * u),
                ),
                Text(
                  player.position.label,
                  style: style.copyWith(fontSize: 12 * u),
                ),
              ],
            ),
            Shirt(kit: kit, number: player.number, size: 60 * u),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(player.name, style: style),
            ),
            SizedBox(height: 6 * u),
          ],
        ),
      ),
    );
  }
}

class Coins extends StatelessWidget {
  const Coins(
    this.amount, {
    super.key,
    this.size = 20,
    this.color = Colors.white,
  });

  final int amount;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$amount coins',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: gold,
            border: Border.all(
              color: const Color(0xFFB87900),
              width: size * .14,
            ),
          ),
        ),
        SizedBox(width: size * .3),
        Text(
          '$amount',
          style: TextStyle(
            fontFamily: displayFont,
            fontSize: size,
            color: color,
          ),
        ),
      ],
    ),
  );
}

/// One burst of confetti that falls and stops.
class Confetti extends StatelessWidget {
  const Confetti({super.key, this.delay = 0});

  /// Share of the animation to wait before the burst, from 0 to 1.
  final double delay;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 2600),
    curve: Interval(delay, 1),
    builder: (_, t, _) =>
        t == 0 ? const SizedBox() : CustomPaint(painter: _ConfettiPainter(t)),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final random = Random(3);
    const colors = [gold, lime, coral, sky, Colors.white];
    for (var i = 0; i < 90; i++) {
      final x = random.nextDouble() * size.width;
      final speed = .6 + random.nextDouble();
      final y = -40 - random.nextDouble() * 160 + t * speed * size.height;
      canvas.save();
      canvas.translate(x + sin(t * 9 + i) * 14, y);
      canvas.rotate(t * 8 * speed + i);
      canvas.drawRect(
        const Rect.fromLTWH(-4, -7, 8, 14),
        Paint()..color = colors[i % colors.length].withValues(alpha: 1 - t * t),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
