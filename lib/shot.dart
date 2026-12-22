import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'widgets.dart';

/// One penalty, seen from behind the kicker.
class Shot {
  const Shot({
    required this.kickerKit,
    required this.keeperKit,
    required this.kickerName,
    required this.kickerNumber,
    required this.keeperNumber,
    required this.goal,
    required this.toRight,
  });

  final Kit kickerKit, keeperKit;
  final String kickerName;
  final int kickerNumber, keeperNumber;
  final bool goal;
  final bool toRight;

  /// Moments in the animation, from 0 to 1.
  static const kickAt = .34;
  static const arriveAt = .56;
  static const duration = Duration(milliseconds: 2600);
}

/// The stadium, goal and players at time [t]. [compact] frames the small
/// picture shown above a question.
class ShotPainter extends CustomPainter {
  ShotPainter(this.shot, this.t, {this.compact = false});

  final Shot shot;
  final double t;
  final bool compact;

  static const _skin = Color(0xFFE8AE84);
  static const _hair = Color(0xFF3A2418);

  double get _run => (t / Shot.kickAt).clamp(0.0, 1.0);
  double get _flight =>
      ((t - Shot.kickAt) / (Shot.arriveAt - Shot.kickAt)).clamp(0.0, 1.0);
  double get _after =>
      ((t - Shot.arriveAt) / (1 - Shot.arriveAt)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Fit the part of the pitch that matters, then push in as the ball flies.
    final view = compact
        ? const Rect.fromLTRB(20, 128, 340, 356)
        : const Rect.fromLTRB(16, 60, 344, 520);
    final zoom = compact ? 1.0 : 1 + .09 * Curves.easeInOut.transform(_flight);
    final scale =
        min(size.width / view.width, size.height / view.height) * zoom;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-view.center.dx, -view.center.dy);

    _stadium(canvas);
    _pitch(canvas);
    _net(canvas);
    _keeper(canvas);
    _posts(canvas);
    // The kicker is nearest the camera, but the ball leaves their boot.
    if (_flight == 0) {
      _ball(canvas);
      _kicker(canvas);
    } else {
      _kicker(canvas);
      _ball(canvas);
    }
    canvas.restore();
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// A thick rounded line with a darker edge: arms and legs.
  void _limb(Canvas canvas, List<Offset> joints, double width, Color color) {
    final path = Path()..addPolygon(joints, false);
    canvas.drawPath(path, _stroke(Color.lerp(color, ink, .6)!, width + 3));
    canvas.drawPath(path, _stroke(color, width));
  }

  void _text(Canvas canvas, String text, Offset centre, double size, Color c) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontFamily: displayFont, fontSize: size, color: c),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      centre - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  void _stadium(Canvas canvas) {
    const sky = Rect.fromLTRB(-600, -500, 960, 250);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF060A24), Color(0xFF2A1B6B)],
        ).createShader(const Rect.fromLTRB(0, 0, 360, 250)),
    );
    // Floodlights.
    for (final x in [22.0, 338.0]) {
      canvas.drawLine(
        Offset(x, 108),
        Offset(x, 150),
        _stroke(Colors.white24, 4),
      );
      canvas.drawCircle(
        Offset(x, 100),
        34,
        _fill(const Color(0x66FFF6C8))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
      for (var i = 0; i < 6; i++) {
        canvas.drawCircle(
          Offset(x - 9 + (i % 3) * 9, 96 + (i ~/ 3) * 9),
          3.4,
          _fill(const Color(0xFFFFFBE0)),
        );
      }
    }
    // The crowd, in tiers. They jump when a goal goes in.
    final random = Random(11);
    final shirts = [
      shot.kickerKit.main,
      shot.keeperKit.main,
      Colors.white,
      gold,
      const Color(0xFF8E9BC9),
    ];
    for (var row = 0; row < 6; row++) {
      final y = 140.0 + row * 17;
      canvas.drawRect(
        Rect.fromLTRB(-600, y + 2, 960, y + 19),
        _fill(Color.lerp(const Color(0xFF151B4A), ink, row.isEven ? 0 : .4)!),
      );
      for (var x = -220.0; x < 580; x += 13) {
        final phase = random.nextDouble() * 2 * pi;
        final jump = shot.goal && _after > 0
            ? max(0.0, sin(_after * 22 + phase)) * 7
            : 0.0;
        final at = Offset(x + (row.isEven ? 0 : 6), y - jump);
        final shirt = shirts[random.nextInt(shirts.length)];
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(at.dx - 5.5, at.dy + 3, 11, 12),
            const Radius.circular(4),
          ),
          _fill(Color.lerp(shirt, ink, .3)!),
        );
        canvas.drawCircle(at, 4.2, _fill(Color.lerp(_skin, ink, .2)!));
        if (jump > 2) {
          for (final side in [-1, 1]) {
            canvas.drawLine(
              at + Offset(side * 4.0, 7),
              at + Offset(side * 8.0, -5),
              _stroke(Color.lerp(shirt, ink, .2)!, 2.5),
            );
          }
        }
      }
    }
    // Pitch-side boards.
    for (var i = -6; i < 12; i++) {
      final board = Rect.fromLTWH(i * 78.0, 238, 76, 20);
      canvas.drawRect(board, _fill(i.isEven ? const Color(0xFF1E63D6) : gold));
      _text(
        canvas,
        i.isEven ? 'CHAMPION' : 'PLAY SMART',
        board.center,
        12,
        i.isEven ? Colors.white : ink,
      );
    }
  }

  void _pitch(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTRB(-600, 258, 960, 1100), _fill(grass));
    // Mown stripes get wider towards the camera.
    var y = 258.0, depth = 16.0;
    for (var i = 0; y < 1100; i++) {
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(-600, y, 1560, depth),
          _fill(const Color(0xFF1B9552)),
        );
      }
      y += depth;
      depth *= 1.25;
    }
    final line = _stroke(Colors.white70, 3);
    canvas.drawLine(const Offset(-600, 292), const Offset(960, 292), line);
    // Six-yard box and penalty spot, in perspective.
    canvas.drawPath(
      Path()
        ..moveTo(54, 292)
        ..lineTo(14, 354)
        ..lineTo(346, 354)
        ..lineTo(306, 292),
      line,
    );
    canvas.drawOval(
      Rect.fromCenter(center: _spot + const Offset(0, 8), width: 18, height: 7),
      _fill(Colors.white70),
    );
  }

  Offset get _spot => compact ? const Offset(180, 322) : const Offset(180, 456);

  static const _mouth = Rect.fromLTRB(46, 152, 314, 292);

  /// Where the ball ends up, and which way the keeper goes.
  double get _side => shot.toRight ? 1 : -1;
  Offset get _target =>
      shot.goal ? Offset(180 + _side * 98, 184) : Offset(180 + _side * 72, 214);

  void _net(Canvas canvas) {
    const back = Rect.fromLTRB(68, 170, 292, 272);
    final panel = Path()
      ..moveTo(_mouth.left, _mouth.top)
      ..lineTo(_mouth.right, _mouth.top)
      ..lineTo(_mouth.right, _mouth.bottom)
      ..lineTo(_mouth.left, _mouth.bottom)
      ..close();
    canvas.drawPath(panel, _fill(const Color(0x550B1238)));
    // The net bulges where a goal hits it.
    final bulge = shot.goal && _after > 0
        ? sin(min(_after * 2.2, 1.0) * pi) * 14 + min(_after * 3, 1.0) * 6
        : 0.0;
    Offset push(Offset p) {
      final d = (p - _target).distance;
      if (bulge == 0 || d > 70) return p;
      return p + Offset(_side * .6, -.8) * bulge * (1 - d / 70);
    }

    final net = _stroke(const Color(0x66FFFFFF), 1);
    void strand(Offset a, Offset b) {
      final path = Path()..moveTo(push(a).dx, push(a).dy);
      for (var i = 1; i <= 12; i++) {
        final p = push(Offset.lerp(a, b, i / 12)!);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, net);
    }

    for (var i = 0; i <= 18; i++) {
      final x = back.left + back.width * i / 18;
      strand(Offset(x, back.top), Offset(x, back.bottom));
      strand(
        Offset(_mouth.left + _mouth.width * i / 18, _mouth.top),
        Offset(x, back.top),
      );
    }
    for (var i = 0; i <= 8; i++) {
      final f = i / 8;
      final y = back.top + back.height * f;
      strand(Offset(back.left, y), Offset(back.right, y));
      final front = _mouth.top + _mouth.height * f;
      strand(Offset(_mouth.left, front), Offset(back.left, y));
      strand(Offset(_mouth.right, front), Offset(back.right, y));
    }
  }

  void _posts(Canvas canvas) {
    final frame = Path()
      ..moveTo(_mouth.left, _mouth.bottom)
      ..lineTo(_mouth.left, _mouth.top)
      ..lineTo(_mouth.right, _mouth.top)
      ..lineTo(_mouth.right, _mouth.bottom);
    canvas.drawPath(frame, _stroke(const Color(0xFF7C86AD), 9));
    canvas.drawPath(frame, _stroke(Colors.white, 6));
  }

  void _keeper(Canvas canvas) {
    final dive = Curves.easeOut.transform(
      ((t - Shot.kickAt - .02) / .22).clamp(0.0, 1.0),
    );
    // A beaten keeper dives the wrong way.
    final way = shot.goal ? -_side : _side;
    final bounce = t < Shot.kickAt ? sin(t * 45).abs() * 4 : 0.0;
    // They drop back to the grass after the dive.
    final fall = Curves.easeIn.transform(((_after - .25) * 2).clamp(0.0, 1.0));

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(180 + way * dive * 50, 291),
        width: 60 + dive * 30,
        height: 9,
      ),
      _fill(Colors.black38),
    );
    canvas.save();
    canvas.translate(
      180 + way * dive * 52,
      250 - bounce - dive * 22 + fall * 52,
    );
    canvas.rotate(way * dive * (1.0 + fall * .45));

    final kit = shot.keeperKit;
    for (final side in [-1.0, 1.0]) {
      final knee = Offset(side * (14 - dive * 6), 18);
      final foot = Offset(side * (15 - dive * 9), 38);
      _limb(canvas, [Offset(side * 7, 2), knee], 11, _skin);
      _limb(canvas, [knee, foot], 10, kit.main);
      canvas.drawOval(
        Rect.fromCenter(
          center: foot + Offset(side * 3, 3),
          width: 17,
          height: 9,
        ),
        _fill(ink),
      );
    }
    final shorts = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-15, -6, 15, 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(shorts, _fill(Color.lerp(kit.main, ink, .5)!));

    // Arms wide while waiting, stretched overhead in the dive.
    for (final side in [-1.0, 1.0]) {
      final shoulder = Offset(side * 15, -33);
      final hand = Offset.lerp(
        Offset(side * 40, -20),
        Offset(side * 12, -88),
        dive,
      )!;
      final elbow = Offset.lerp(
        Offset(side * 32, -36),
        Offset(side * 22, -62),
        dive,
      )!;
      _limb(canvas, [shoulder, elbow, hand], 9, kit.main);
      canvas.drawCircle(hand, 9.5, _fill(ink));
      canvas.drawCircle(hand, 8, _fill(lime));
      canvas.drawLine(
        hand - const Offset(4, 3),
        hand + const Offset(4, -3),
        _stroke(Colors.white, 2),
      );
    }

    final torso = Path()
      ..moveTo(-18, -38)
      ..quadraticBezierTo(0, -45, 18, -38)
      ..lineTo(14, -2)
      ..lineTo(-14, -2)
      ..close();
    canvas.drawPath(torso, _fill(kit.main));
    canvas.drawPath(torso, _stroke(Color.lerp(kit.main, ink, .6)!, 2));
    _text(canvas, '${shot.keeperNumber}', const Offset(0, -21), 17, kit.trim);
    _face(canvas, const Offset(0, -55), shot.goal && _after > 0);
    canvas.restore();
  }

  void _face(Canvas canvas, Offset c, bool beaten) {
    canvas.drawCircle(c, 14.5, _fill(Color.lerp(_skin, ink, .5)!));
    canvas.drawCircle(c, 13, _fill(_skin));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 13.5),
      pi * 1.02,
      pi * .96,
      false,
      _fill(_hair),
    );
    for (final side in [-1.0, 1.0]) {
      final eye = c + Offset(side * 5, 0);
      canvas.drawCircle(eye, 3, _fill(Colors.white));
      canvas.drawCircle(eye + Offset(0, beaten ? 1 : 0), 1.6, _fill(ink));
      canvas.drawLine(
        eye + Offset(-3, beaten ? -4 - side * 1.5 : -5),
        eye + Offset(3, beaten ? -4 + side * 1.5 : -5),
        _stroke(_hair, 1.6),
      );
    }
    final lips = Rect.fromCenter(
      center: c + Offset(0, beaten ? 9 : 5),
      width: 9,
      height: 6,
    );
    canvas.drawArc(lips, beaten ? pi : 0, pi, false, _stroke(ink, 1.8));
  }

  void _kicker(Canvas canvas) {
    final run = Curves.easeIn.transform(_run);
    final strike = Curves.easeOut.transform(
      ((t - Shot.kickAt) * 7).clamp(0.0, 1.0),
    );
    final size = compact ? .5 : 1.12;
    final from = _spot + Offset(-112 * size, 96 * size);
    final to = _spot + Offset(-30 * size, 16 * size);
    final feet = Offset.lerp(from, to, run)!;
    final stride = _run < 1 ? sin(_run * pi * 5) : 0.0;
    final cheer = shot.goal && _after > 0 ? min(_after * 3, 1.0) : 0.0;

    canvas.drawOval(
      Rect.fromCenter(center: feet, width: 62 * size, height: 12 * size),
      _fill(Colors.black38),
    );
    canvas.save();
    canvas.translate(feet.dx, feet.dy - max(0.0, sin(cheer * pi)) * 14 * size);
    canvas.scale(size);

    final kit = shot.kickerKit;
    void leg(double side, Offset knee, Offset foot) {
      final hip = Offset(side * 10, -56);
      _limb(canvas, [hip, knee], 14, _skin);
      _limb(canvas, [knee, foot], 12, kit.main);
      canvas.drawLine(
        Offset.lerp(knee, foot, .25)!,
        Offset.lerp(knee, foot, .25)! + const Offset(.1, 0),
        _stroke(kit.trim, 12),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: foot + const Offset(1, 2),
          width: 18,
          height: 12,
        ),
        _fill(ink),
      );
      canvas.drawCircle(foot + const Offset(1, 5), 2, _fill(lime));
    }

    // Standing leg, then the kicking leg which swings through the ball.
    leg(
      -1,
      Offset(-13 - stride * 4, -30 - max(0.0, stride) * 10),
      Offset(-13 - stride * 7, -2 - max(0.0, stride) * 22),
    );
    final back = _run >= 1 ? 1.0 : 0.0;
    leg(
      1,
      Offset.lerp(
        Offset(13 + stride * 4, -30 - max(0.0, -stride) * 10 - back * 4),
        const Offset(30, -40),
        strike,
      )!,
      Offset.lerp(
        Offset(13 + stride * 7, -2 - max(0.0, -stride) * 22 - back * 16),
        const Offset(44, -30),
        strike,
      )!,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-20, -66, 20, -46),
        const Radius.circular(7),
      ),
      _fill(kit.trim),
    );
    for (final side in [-1.0, 1.0]) {
      final swing = stride * side * 9;
      final elbow = Offset.lerp(
        Offset(side * 34, -92 + swing),
        Offset(side * 34, -130),
        cheer,
      )!;
      final hand = Offset.lerp(
        Offset(side * 38, -72 + swing * 1.6),
        Offset(side * 30, -156),
        cheer,
      )!;
      _limb(canvas, [Offset(side * 20, -106), elbow, hand], 10, _skin);
      _limb(
        canvas,
        [
          Offset(side * 20, -106),
          Offset.lerp(Offset(side * 20, -106), elbow, .65)!,
        ],
        13,
        kit.main,
      );
    }
    final torso = Path()
      ..moveTo(-26, -110)
      ..quadraticBezierTo(0, -122, 26, -110)
      ..lineTo(19, -62)
      ..lineTo(-19, -62)
      ..close();
    canvas.drawPath(torso, _fill(kit.main));
    canvas.drawPath(torso, _stroke(Color.lerp(kit.main, ink, .6)!, 2.5));
    final name = shot.kickerName.toUpperCase();
    _text(
      canvas,
      name,
      const Offset(0, -101),
      name.length > 8 ? 7.5 : 10,
      kit.trim,
    );
    _text(canvas, '${shot.kickerNumber}', const Offset(0, -82), 27, kit.trim);
    // The back of the head.
    canvas.drawRect(const Rect.fromLTRB(-6, -124, 6, -112), _fill(_skin));
    for (final side in [-1.0, 1.0]) {
      canvas.drawCircle(Offset(side * 16, -134), 4.5, _fill(_skin));
    }
    canvas.drawCircle(
      const Offset(0, -136),
      17.5,
      _fill(Color.lerp(_hair, ink, .6)!),
    );
    canvas.drawCircle(const Offset(0, -136), 16, _fill(_hair));
    canvas.drawArc(
      const Rect.fromLTRB(-11, -149, 9, -131),
      pi * 1.05,
      pi * .5,
      false,
      _stroke(const Color(0x55FFFFFF), 3),
    );
    canvas.restore();
  }

  Offset _ballAt(double f) {
    final p = Curves.easeOut.transform(f);
    return Offset.lerp(_spot, _target, p)! - Offset(0, sin(p * pi) * 26);
  }

  void _ball(Canvas canvas) {
    var at = _ballAt(_flight);
    if (_after > 0) {
      at = shot.goal
          // Drops down inside the net.
          ? _target +
                Offset(-_side * 8, 74) * Curves.bounceOut.transform(_after)
          // Parried away off the gloves.
          : Offset.lerp(
                  _target,
                  Offset(180 + _side * 170, 300),
                  Curves.easeOut.transform(_after),
                )! -
                Offset(0, sin(_after * pi) * 60);
    }
    // Nearer the camera means bigger.
    final near = (1 - _flight) * (compact ? .5 : 1);
    final r = 9 + 8 * near;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(at.dx, _flight < 1 ? _spot.dy + 8 - _flight * 160 : 292),
        width: r * 2,
        height: r * .5,
      ),
      _fill(Colors.black38),
    );
    // A streak behind a fast ball.
    if (_flight > 0 && _flight < 1) {
      for (var i = 4; i >= 1; i--) {
        canvas.drawCircle(
          _ballAt(max(0.0, _flight - i * .07)),
          r * (1 - i * .14),
          _fill(Colors.white.withValues(alpha: .28 - i * .05)),
        );
      }
    }
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(_side * (_flight * 9 + _after * 4));
    canvas.drawCircle(Offset.zero, r + 1.5, _fill(ink));
    canvas.drawCircle(Offset.zero, r, _fill(Colors.white));
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    Path pentagon(Offset c, double radius, double turn) => Path()
      ..addPolygon([
        for (var i = 0; i < 5; i++)
          c +
              Offset(cos(turn + i * 2 * pi / 5), sin(turn + i * 2 * pi / 5)) *
                  radius,
      ], true);
    canvas.drawPath(pentagon(Offset.zero, r * .4, -pi / 2), _fill(ink));
    for (var i = 0; i < 5; i++) {
      final a = -pi / 2 + i * 2 * pi / 5;
      final out = Offset(cos(a), sin(a));
      canvas.drawLine(out * r * .4, out * r, _stroke(ink, r * .09));
      canvas.drawPath(pentagon(out * r, r * .34, a + pi), _fill(ink));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ShotPainter old) =>
      old.t != t || old.shot != shot || old.compact != compact;
}

/// The full-screen replay after an answer. Tap to skip.
class ShotReplay extends StatelessWidget {
  const ShotReplay({
    super.key,
    required this.animation,
    required this.shot,
    required this.banner,
    required this.good,
    required this.score,
    required this.onSkip,
  });

  final Animation<double> animation;
  final Shot shot;
  final String banner;

  /// Whether the result is good news for the player.
  final bool good;

  /// The score before and after the ball arrives.
  final (String, String) score;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => Material(
    color: night,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSkip,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = animation.value;
          final arrived = t >= Shot.arriveAt;
          final pop = Curves.elasticOut.transform(
            ((t - Shot.arriveAt) / .28).clamp(0.0, 1.0),
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: ShotPainter(shot, t)),
              if (arrived && good) const Confetti(),
              SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Panel(
                      padding: 8,
                      child: Text(
                        arrived ? score.$2 : score.$1,
                        style: headline.copyWith(color: gold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (arrived)
                      Transform.scale(
                        scale: pop,
                        child: Transform.rotate(
                          angle: -.06,
                          child: FittedBox(
                            child: Text(
                              banner,
                              style: headline.copyWith(
                                fontSize: 68,
                                color: good ? gold : coral,
                                shadows: const [
                                  Shadow(color: ink, offset: Offset(0, 6)),
                                  Shadow(color: ink, blurRadius: 14),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      'Tap to skip',
                      style: body.copyWith(fontSize: 13, color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
