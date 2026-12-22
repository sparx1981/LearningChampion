import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'reasoning.dart';
import 'spatial.dart';
import 'theme.dart';

/// Draws a picture code made by `reasoning.dart`.
class FigureView extends StatelessWidget {
  const FigureView(this.code, {super.key, this.size = 72});

  final String code;
  final double size;

  String get _label {
    final parts = code.split(':');
    if (parts[0] == 'g') return 'Block shape ${parts[1]}';
    if (parts[0] == 'p') return 'Paper with holes at ${parts[1]}';
    if (parts[0] == 'q') return 'Paper fold ${parts[2]} ${parts[3]}';
    if (parts[0] == 'n') return 'Cube net ${parts[1]}';
    if (parts[0] == 'c') {
      final [top, front, right] = [
        for (final m in parts[1].split('.')) markNames[int.parse(m)],
      ];
      return 'Cube with $top on top, $front at the front, $right on the side';
    }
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
    switch (parts[0]) {
      case 'p':
        _paperSheet(canvas, size.width, fullPaper, holesFrom(parts[1]));
        return;
      case 'q':
        final [x, y, w, h] = [
          for (final v in parts[1].split('.')) int.parse(v),
        ];
        final paper = (x: x, y: y, w: w, h: h);
        _paperSheet(canvas, size.width, paper, holesFrom(parts[3]));
        if (parts[2] != '-') _foldMark(canvas, size.width, paper, parts[2]);
        return;
      case 'n':
        final cells = [
          for (final c in parts[1].split(','))
            [for (final v in c.split('.')) int.parse(v)],
        ];
        final wide = cells.map((c) => c[0]).reduce(max) + 1;
        final high = cells.map((c) => c[1]).reduce(max) + 1;
        final unit = size.width / max(wide, high);
        final left = (size.width - wide * unit) / 2;
        final top = (size.height - high * unit) / 2;
        for (final [x, y, mark] in cells) {
          final box = Rect.fromLTWH(
            left + x * unit,
            top + y * unit,
            unit,
            unit,
          );
          canvas.drawRect(box, Paint()..color = Colors.white);
          canvas.drawRect(box, line);
          _mark(canvas, mark, box.center, Offset(unit, 0), Offset(0, unit));
        }
        return;
      case 'c':
        _cube(canvas, size.width, [
          for (final m in parts[1].split('.')) int.parse(m),
        ], line);
        return;
    }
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

  /// Three faces of a cube, seen from a corner so that all are squashed by
  /// the same amount: top, front (left) and side (right).
  void _cube(Canvas canvas, double size, List<int> marks, Paint line) {
    final s = size * .5;
    final middle = Offset(size / 2, size / 2);
    final right = Offset(s * sqrt(3) / 2, -s / 2);
    final left = Offset(-s * sqrt(3) / 2, -s / 2);
    final down = Offset(0, s);
    void face(Offset origin, Offset u, Offset v, int mark, Color color) {
      final path = Path()
        ..addPolygon([origin, origin + u, origin + u + v, origin + v], true);
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(path, line);
      _mark(canvas, mark, origin + (u + v) / 2, u, v);
    }

    face(middle + left, right, -left, marks[0], Colors.white);
    face(middle + left, -left, down, marks[1], const Color(0xFFDDE2F8));
    face(middle, right, down, marks[2], const Color(0xFFC3CAEA));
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
  Widget build(BuildContext context) {
    // The marks on a net are too small to make out in a little card.
    final size = max(this.size, switch (code?.split(':').first) {
      'n' => 120.0,
      'c' => 80.0,
      _ => 0.0,
    });
    return Container(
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
}

/// One of the six cube marks, lying on a face whose sides are [u] and [v].
void _mark(Canvas canvas, int mark, Offset centre, Offset u, Offset v) {
  Offset at(double a, double b) => centre + u * a + v * b;
  Path polygon(List<Offset> points) => Path()..addPolygon(points, true);
  Path circle(double r) => polygon([
    for (var i = 0; i < 32; i++) at(r * cos(i * pi / 16), r * sin(i * pi / 16)),
  ]);
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = u.distance * .08
    ..color = ink;
  final solid = Paint()..color = ink;
  const r = .27;
  final square = polygon([at(-r, -r), at(r, -r), at(r, r), at(-r, r)]);
  switch (mark) {
    case 0:
      canvas.drawPath(circle(.3), stroke);
    case 1:
      canvas.drawPath(circle(.3), solid);
    case 2:
      canvas.drawPath(square, stroke);
    case 3:
      canvas.drawPath(square, solid);
    case 4:
      stroke.strokeWidth = u.distance * .14;
      canvas.drawLine(at(-.32, 0), at(.32, 0), stroke);
      canvas.drawLine(at(0, -.32), at(0, .32), stroke);
    default:
      // A target: a ring with a dot in it.
      canvas.drawPath(circle(.33), stroke);
      canvas.drawPath(circle(.13), solid);
  }
}

const _paperColour = Color(0xFFFFE08A);

/// Where [paper] lies on a sheet drawn [size] wide.
Rect _paperRect(double size, Paper paper) {
  final unit = size / paperCells;
  return Rect.fromLTWH(
    paper.x * unit,
    paper.y * unit,
    paper.w * unit,
    paper.h * unit,
  );
}

/// The folded paper over a faint outline of the whole sheet.
void _paperSheet(
  Canvas canvas,
  double size,
  Paper paper,
  Iterable<(int, int)> holes,
) {
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = size / 45
    ..color = ink;
  canvas.drawRect(
    Offset.zero & Size.square(size),
    Paint()
      ..style = PaintingStyle.stroke
      ..color = ink.withValues(alpha: .25),
  );
  canvas.drawRect(_paperRect(size, paper), Paint()..color = _paperColour);
  canvas.drawRect(_paperRect(size, paper), line);
  final unit = size / paperCells;
  for (final (x, y) in holes) {
    canvas.drawCircle(
      Offset((x + .5) * unit, (y + .5) * unit),
      unit * .28,
      Paint()..color = ink,
    );
  }
}

/// A dotted fold line, with an arrow from the half that moves.
void _foldMark(Canvas canvas, double size, Paper paper, String side) {
  final rect = _paperRect(size, paper);
  final upright = side == 'l' || side == 'r';
  final paint = Paint()
    ..color = ink
    ..strokeWidth = size / 40;
  final start = upright ? rect.topCenter : rect.centerLeft;
  final end = upright ? rect.bottomCenter : rect.centerRight;
  for (var i = 0; i < 8; i += 2) {
    canvas.drawLine(
      Offset.lerp(start, end, i / 8)!,
      Offset.lerp(start, end, (i + 1) / 8)!,
      paint,
    );
  }
  final way = switch (side) {
    'l' => const Offset(1, 0),
    'r' => const Offset(-1, 0),
    't' => const Offset(0, 1),
    _ => const Offset(0, -1),
  };
  final reach = (upright ? rect.width : rect.height) * .3;
  final tip = rect.center + way * reach;
  final across = Offset(-way.dy, way.dx);
  canvas.drawLine(rect.center - way * reach, tip, paint);
  for (final wing in [across, -across]) {
    canvas.drawLine(tip, tip - (way - wing) * (size / 14), paint);
  }
}

/// Shows the punched paper opening out, one fold at a time.
class UnfoldView extends StatefulWidget {
  const UnfoldView(this.code, {super.key, this.size = 120});

  /// The folds and holes, as 'lt:1.2,3.3'.
  final String code;
  final double size;

  @override
  State<UnfoldView> createState() => _UnfoldViewState();
}

class _UnfoldViewState extends State<UnfoldView>
    with SingleTickerProviderStateMixin {
  late final String folds = widget.code.split(':')[0];
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1100 * folds.length),
  )..forward();

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        label: 'The paper opening out',
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE8ECFF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedBuilder(
            animation: _open,
            builder: (_, _) => CustomPaint(
              size: Size.square(widget.size),
              painter: _UnfoldPainter(widget.code, _open.value),
            ),
          ),
        ),
      ),
      TextButton(
        onPressed: () => _open.forward(from: 0),
        child: const Text('Watch it again'),
      ),
    ],
  );
}

class _UnfoldPainter extends CustomPainter {
  const _UnfoldPainter(this.code, this.t);

  final String code;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final [folds, punched] = code.split(':');
    final steps = foldSteps(folds);
    var holes = holesFrom(punched).toSet();
    var paper = steps.last;
    final done = t * folds.length;
    for (var k = 0; k < folds.length; k++) {
      final i = folds.length - 1 - k;
      final p = (done - k).clamp(0.0, 1.0);
      final line = foldLine(steps[i], folds[i]);
      if (p < 1) {
        // Draw what is flat, then the flap swinging over the fold.
        _paperSheet(canvas, size.width, paper, holes);
        final at = line * size.width / paperCells;
        final upright = folds[i] == 'l' || folds[i] == 'r';
        final turn = cos(pi * p);
        canvas.save();
        canvas.translate(upright ? at : 0, upright ? 0 : at);
        canvas.scale(upright ? turn : 1, upright ? 1 : turn);
        canvas.translate(upright ? -at : 0, upright ? 0 : -at);
        final rect = _paperRect(size.width, paper);
        canvas.drawRect(rect, Paint()..color = const Color(0xFFFFD050));
        final unit = size.width / paperCells;
        for (final (x, y) in holes) {
          canvas.drawCircle(
            Offset((x + .5) * unit, (y + .5) * unit),
            unit * .28,
            Paint()..color = ink,
          );
        }
        canvas.restore();
        return;
      }
      holes = {...holes, for (final h in holes) reflected(h, line, folds[i])};
      paper = steps[i];
    }
    _paperSheet(canvas, size.width, paper, holes);
  }

  @override
  bool shouldRepaint(_UnfoldPainter old) => old.t != t || old.code != code;
}
