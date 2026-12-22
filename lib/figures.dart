import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'reasoning.dart';
import 'theme.dart';

/// Draws a picture code made by `reasoning.dart`.
class FigureView extends StatelessWidget {
  const FigureView(this.code, {super.key, this.size = 72});

  final String code;
  final double size;

  String get _label {
    final parts = code.split(':');
    if (parts[0] == 'g') return 'Block shape ${parts[1]}';
    final [shape, fill, count, turn] = [
      for (final p in parts.skip(1)) int.parse(p),
    ];
    return '$count ${fillNames[fill]} ${shapeNames[shape]}'
        '${shape == arrowShape ? ' turned ${turn * 45}' : ''}';
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: _label,
    child: CustomPaint(size: Size.square(size), painter: _FigurePainter(code)),
  );
}

class _FigurePainter extends CustomPainter {
  const _FigurePainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    final parts = code.split(':');
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 30
      ..strokeJoin = StrokeJoin.round
      ..color = ink;
    if (parts[0] == 'g') {
      final cells = [
        for (final c in parts[1].split(','))
          (int.parse(c.split('.')[0]), int.parse(c.split('.')[1])),
      ];
      final wide = cells.map((c) => c.$1).reduce(max) + 1;
      final high = cells.map((c) => c.$2).reduce(max) + 1;
      final unit = size.width / max(4, max(wide, high));
      final left = (size.width - wide * unit) / 2;
      final top = (size.height - high * unit) / 2;
      for (final (x, y) in cells) {
        final box = Rect.fromLTWH(left + x * unit, top + y * unit, unit, unit);
        canvas.drawRect(box, Paint()..color = royal);
        canvas.drawRect(box, line);
      }
      return;
    }
    final [shape, fill, count, turn] = [
      for (final p in parts.skip(1)) int.parse(p),
    ];
    final places = [
      [const Offset(.5, .5)],
      [const Offset(.28, .5), const Offset(.72, .5)],
      [const Offset(.5, .28), const Offset(.28, .72), const Offset(.72, .72)],
      [
        const Offset(.28, .28),
        const Offset(.72, .28),
        const Offset(.28, .72),
        const Offset(.72, .72),
      ],
    ][count - 1];
    final r = size.width * (count == 1 ? .36 : .19);
    for (final at in places) {
      canvas.save();
      canvas.translate(at.dx * size.width, at.dy * size.height);
      canvas.rotate(turn * pi / 4);
      final path = _outline(shape, r);
      if (fill == 2) canvas.drawPath(path, Paint()..color = royal);
      if (fill == 1) {
        canvas.save();
        canvas.clipPath(path);
        for (var x = -r * 2; x < r * 2; x += r / 2.5) {
          canvas.drawLine(Offset(x, -r), Offset(x + r, r), line);
        }
        canvas.restore();
      }
      canvas.drawPath(path, line);
      canvas.restore();
    }
  }

  Path _outline(int shape, double r) {
    Path polygon(List<Offset> points) => Path()..addPolygon(points, true);
    Offset spoke(double turns, double length) =>
        Offset(sin(turns * 2 * pi) * length, -cos(turns * 2 * pi) * length);
    return switch (shape) {
      0 => Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
      1 =>
        Path()..addRect(Rect.fromCircle(center: Offset.zero, radius: r * .85)),
      2 => polygon([for (var i = 0; i < 3; i++) spoke(i / 3, r)]),
      3 => polygon([
        for (var i = 0; i < 10; i++) spoke(i / 10, i.isEven ? r : r * .45),
      ]),
      arrowShape => polygon([
        Offset(0, -r),
        Offset(r * .75, -r * .15),
        Offset(r * .3, -r * .15),
        Offset(r * .3, r),
        Offset(-r * .3, r),
        Offset(-r * .3, -r * .15),
        Offset(-r * .75, -r * .15),
      ]),
      _ => polygon([for (var i = 0; i < 5; i++) spoke(i / 5, r)]),
    };
  }

  @override
  bool shouldRepaint(_FigurePainter old) => old.code != code;
}

/// A white card holding one picture.
class FigureCard extends StatelessWidget {
  const FigureCard(this.code, {super.key, this.size = 72});

  /// Null draws a question mark, for the missing picture.
  final String? code;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: const Color(0xFFE8ECFF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: code == null
        ? SizedBox.square(
            dimension: size,
            child: Center(
              child: Text(
                '?',
                style: TextStyle(
                  fontFamily: displayFont,
                  fontSize: size * .6,
                  color: ink,
                ),
              ),
            ),
          )
        : FigureView(code!, size: size),
  );
}
