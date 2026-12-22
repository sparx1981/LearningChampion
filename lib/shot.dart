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
    required this.goal,
    required this.toRight,
    this.kickerBoy = 0,
    this.keeperBoy = 0,
  });

  /// Positions in [kits].
  final int kickerKit, keeperKit;
  final String kickerName;
  final int kickerNumber;
  final bool goal;
  final bool toRight;

  /// Which painted boy is playing, from 0 to [boys] - 1.
  final int kickerBoy, keeperBoy;
  static const boys = 4;

  static const _kickerPoses = [
    _Pose.run,
    _Pose.run2,
    _Pose.windup,
    _Pose.strike,
    _Pose.cheer,
  ];
  static const _keeperPoses = [_Pose.ready, _Pose.leap, _Pose.dive];

  /// Loads every picture this shot needs, so no pose flickers in late.
  void precache(BuildContext context) {
    for (final name in [
      'stadium',
      'ball',
      for (final pose in _kickerPoses) '${pose.name}_${kickerBoy}_$kickerKit',
      for (final pose in _keeperPoses) '${pose.name}_${keeperBoy}_$keeperKit',
    ]) {
      precacheImage(AssetImage('assets/art/$name.webp'), context);
    }
  }

  /// Moments in the animation, from 0 to 1.
  static const kickAt = .34;
  static const arriveAt = .56;
  static const duration = Duration(milliseconds: 2600);
}

/// A painted player, placed by one point of the original 1024px picture.
class _Pose {
  const _Pose(this.name, this.box, this.anchor, {this.shirt, this.tilt = 0});

  final String name;

  /// Where the trimmed picture sat in the original.
  final Rect box;

  /// Usually the feet, under the head.
  final Offset anchor;

  /// Centre of the back of the shirt, for the name and number.
  final Offset? shirt;
  final double tilt;

  static const run = _Pose(
    'run',
    Rect.fromLTRB(239, 21, 713, 987),
    Offset(522, 986),
    shirt: Offset(510, 415),
  );
  static const run2 = _Pose(
    'run2',
    Rect.fromLTRB(324, 22, 775, 958),
    Offset(547, 986),
    shirt: Offset(510, 420),
  );
  static const windup = _Pose(
    'windup',
    Rect.fromLTRB(77, 14, 912, 951),
    Offset(505, 960),
    shirt: Offset(518, 425),
    tilt: -.12,
  );
  static const strike = _Pose(
    'strike',
    Rect.fromLTRB(89, 19, 914, 998),
    Offset(450, 997),
    shirt: Offset(462, 420),
    tilt: -.3,
  );
  static const cheer = _Pose(
    'cheer',
    Rect.fromLTRB(197, 27, 828, 982),
    Offset(502, 981),
    shirt: Offset(502, 400),
  );
  static const ready = _Pose(
    'ready',
    Rect.fromLTRB(47, 40, 971, 909),
    Offset(509, 905),
  );
  static const leap = _Pose(
    'leap',
    Rect.fromLTRB(18, 35, 1002, 904),
    Offset(530, 450),
  );
  static const dive = _Pose(
    'dive',
    Rect.fromLTRB(13, 214, 1005, 762),
    Offset(509, 488),
  );
}

/// The painted stadium and players at time [t]. Positions are measured on the
/// 720 x 1280 stadium picture. [compact] frames the small picture shown above
/// a question.
class ShotScene extends StatelessWidget {
  const ShotScene({
    super.key,
    required this.shot,
    required this.t,
    this.compact = false,
  });

  final Shot shot;
  final double t;
  final bool compact;

  static const size = Size(720, 1280);
  static const _sky = Color(0xFF0E1530);

  double get _run => (t / Shot.kickAt).clamp(0.0, 1.0);
  double get _flight =>
      ((t - Shot.kickAt) / (Shot.arriveAt - Shot.kickAt)).clamp(0.0, 1.0);
  double get _after =>
      ((t - Shot.arriveAt) / (1 - Shot.arriveAt)).clamp(0.0, 1.0);
  double get _side => shot.toRight ? 1 : -1;

  Offset get _spot => compact ? const Offset(392, 790) : const Offset(400, 990);
  Offset get _target => shot.goal
      ? Offset(360 + _side * 250, 490)
      : Offset(360 + _side * 190, 570);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth, height = box.maxHeight;
      // Full screen keeps both posts in view; the small picture fills its box.
      final scale = compact
          ? max(width / 720, height / 430)
          : min(width / 690, height / 1000);
      final left = width / 2 - 360 * scale;
      final top = compact
          ? height / 2 - 640 * scale
          : max(height - 1280 * scale, -250 * scale);
      final zoom = compact
          ? 1.0
          : 1 + .08 * Curves.easeInOut.transform(_flight);
      final ball = _ball();
      final kicker = _kicker();
      return ClipRect(
        child: ColoredBox(
          color: _sky,
          child: Transform.scale(
            scale: zoom,
            child: Stack(
              children: [
                Positioned(
                  left: left,
                  top: top,
                  width: 720 * scale,
                  height: 1280 * scale,
                  child: FittedBox(
                    child: SizedBox.fromSize(
                      size: size,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(child: _art('stadium')),
                          const Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            height: 110,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [_sky, Color(0x000E1530)],
                                ),
                              ),
                            ),
                          ),
                          _keeper(),
                          if (shot.goal && _after > 0) _impact(),
                          // The ball leaves the boot, so it starts behind.
                          if (_flight == 0) ...[
                            ball,
                            kicker,
                          ] else ...[
                            kicker,
                            ball,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _art(String name) => Image.asset(
    'assets/art/$name.webp',
    fit: BoxFit.fill,
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );

  /// A player with [pose]'s anchor at [at]; [k] is the size of one pixel.
  Widget _player(
    _Pose pose,
    int boy,
    int kit,
    Offset at,
    double k, {
    bool mirrored = false,
    double angle = 0,
    Widget? overlay,
  }) {
    final rect = Rect.fromLTWH(
      at.dx +
          (mirrored
                  ? pose.anchor.dx - pose.box.right
                  : pose.box.left - pose.anchor.dx) *
              k,
      at.dy + (pose.box.top - pose.anchor.dy) * k,
      pose.box.width * k,
      pose.box.height * k,
    );
    Widget child = _art('${pose.name}_${boy}_$kit');
    if (mirrored) child = Transform.flip(flipX: true, child: child);
    if (overlay != null) {
      child = Stack(
        children: [
          Positioned.fill(child: child),
          overlay,
        ],
      );
    }
    return Positioned.fromRect(
      rect: rect,
      child: angle == 0 ? child : Transform.rotate(angle: angle, child: child),
    );
  }

  Widget _keeper() {
    final dive = Curves.easeOut.transform(
      ((t - Shot.kickAt - .02) / .2).clamp(0.0, 1.0),
    );
    const feet = 700.0;
    if (dive == 0) {
      // On their toes while the kicker runs up.
      final bounce = sin(t * 45).abs() * 7;
      return _player(
        _Pose.ready,
        shot.keeperBoy,
        shot.keeperKit,
        Offset(360, feet - bounce),
        .23,
      );
    }
    // A beaten keeper dives the wrong way, then everyone drops to the grass.
    final way = shot.goal ? -_side : _side;
    final fall = Curves.easeIn.transform(((_after - .2) * 2).clamp(0.0, 1.0));
    final at = Offset(360 + way * dive * 180, 605 - dive * 65 + fall * 60);
    // Pushing off first, then stretched out flat.
    final leaping = dive < .6;
    return _player(
      leaping ? _Pose.leap : _Pose.dive,
      shot.keeperBoy,
      shot.keeperKit,
      at,
      leaping ? .24 : .25,
      mirrored: way > 0,
      angle: way * (.12 - fall * .2),
    );
  }

  Widget _kicker() {
    final run = Curves.easeIn.transform(_run);
    final size = compact ? .42 : 1.0;
    final from = _spot + Offset(-250 * size, 280 * size);
    final to = _spot + Offset(-175 * size, 125 * size);
    var feet = Offset.lerp(from, to, run)!;
    final cheering = shot.goal && _after > .12;
    final pose = cheering
        ? _Pose.cheer
        : _run >= 1
        ? _Pose.strike
        : _run >= .76
        ? _Pose.windup
        // Left foot, right foot.
        : (_run * 6).floor().isEven
        ? _Pose.run
        : _Pose.run2;
    // Bobbing strides on the way in, and jumps for joy afterwards.
    if (pose == _Pose.run || pose == _Pose.run2) {
      feet -= Offset(0, sin(_run * pi * 6).abs() * 22 * size);
    }
    if (cheering) {
      feet -= Offset(0, sin(_after * pi * 4).abs() * 40 * size);
    }
    final k = (.57 - .12 * run) * size;
    return _player(
      pose,
      shot.kickerBoy,
      shot.kickerKit,
      feet,
      k,
      overlay: _lettering(pose, k),
    );
  }

  /// The player's name and number on the back of the shirt.
  Widget _lettering(_Pose pose, double k) {
    final at = (pose.shirt! - pose.box.topLeft) * k;
    final trim = kits[shot.kickerKit].trim;
    final name = shot.kickerName.toUpperCase();
    Widget line(String text, double size) => Text(
      text,
      maxLines: 1,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontFamily: displayFont,
        fontSize: size * k,
        height: 1.05,
        color: trim,
        decoration: TextDecoration.none,
        shadows: const [Shadow(color: Colors.black26, offset: Offset(0, 2))],
      ),
    );
    return Positioned(
      left: at.dx - 120 * k,
      top: at.dy - 100 * k,
      width: 240 * k,
      height: 200 * k,
      child: Transform.rotate(
        angle: pose.tilt,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            line(name, name.length > 8 ? 30 : 42),
            line('${shot.kickerNumber}', 112),
          ],
        ),
      ),
    );
  }

  Offset _ballAt(double f) {
    final p = Curves.easeOut.transform(f);
    return Offset.lerp(_spot, _target, p)! - Offset(0, sin(p * pi) * 70);
  }

  Widget _ball() {
    var at = _ballAt(_flight);
    if (_after > 0) {
      at = shot.goal
          // Drops down inside the net.
          ? _target +
                Offset(-_side * 20, 170) * Curves.bounceOut.transform(_after)
          // Parried away off the gloves.
          : Offset.lerp(
                  _target,
                  Offset(360 + _side * 285, 790),
                  Curves.easeOut.transform(_after),
                )! -
                Offset(0, sin(_after * pi) * 190);
    }
    final start = compact ? 26.0 : 58.0;
    final r = start + (24 - start) * Curves.easeOut.transform(_flight);
    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // A streak behind a fast ball.
          if (_flight > 0 && _flight < 1)
            for (var i = 4; i >= 1; i--)
              Positioned.fromRect(
                rect: Rect.fromCircle(
                  center: _ballAt(max(0.0, _flight - i * .07)),
                  radius: r * (1 - i * .14),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .34 - i * .06),
                  ),
                ),
              ),
          Positioned.fromRect(
            rect: Rect.fromCircle(center: at, radius: r),
            child: Transform.rotate(
              angle: _side * (_flight * 9 + _after * 4),
              child: _art('ball'),
            ),
          ),
        ],
      ),
    );
  }

  /// A ring of light where the ball hits the net.
  Widget _impact() {
    final grow = (_after * 3).clamp(0.0, 1.0);
    return Positioned.fromRect(
      rect: Rect.fromCircle(center: _target, radius: 25 + grow * 90),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 1 - grow),
            width: 8,
          ),
        ),
      ),
    );
  }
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
              ShotScene(shot: shot, t: t),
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
