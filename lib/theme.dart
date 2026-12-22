import 'package:material_ui/material_ui.dart';

const night = Color(0xFF0B1238);
const royal = Color(0xFF2A1B6B);
const grass = Color(0xFF17834A);
const gold = Color(0xFFFFC83D);
const lime = Color(0xFF9BE564);
const coral = Color(0xFFFF6B5E);
const sky = Color(0xFF4FC3F7);
const ink = Color(0xFF101633);

const displayFont = 'Lilita';

const headline = TextStyle(
  fontFamily: displayFont,
  fontSize: 28,
  color: Colors.white,
  shadows: [Shadow(color: Colors.black45, offset: Offset(0, 3))],
);
const body = TextStyle(fontSize: 17, color: Colors.white, height: 1.3);

ThemeData appTheme() => ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: gold,
    brightness: Brightness.dark,
  ),
  scaffoldBackgroundColor: night,
);

/// Floodlit stadium: night sky, light beams and a striped pitch.
class _StadiumPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [night, royal],
        ).createShader(rect),
    );
    for (final x in [0.0, size.width]) {
      final beam = Path()
        ..moveTo(x, 0)
        ..lineTo(size.width / 2 - 90, size.height * .75)
        ..lineTo(size.width / 2 + 90, size.height * .75)
        ..close();
      canvas.drawPath(beam, Paint()..color = const Color(0x0FFFFFFF));
      canvas.drawCircle(
        Offset(x, 0),
        70,
        Paint()
          ..color = const Color(0x55FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
    }
    final top = size.height * .76;
    final stripe = (size.height - top) / 5;
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, top + i * stripe, size.width, stripe + 1),
        Paint()..color = i.isEven ? grass : const Color(0xFF12703F),
      );
    }
    final line = Paint()
      ..color = Colors.white38
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawLine(Offset(0, top), Offset(size.width, top), line);
    canvas.drawCircle(Offset(size.width / 2, size.height), 70, line);
  }

  @override
  bool shouldRepaint(_StadiumPainter oldDelegate) => false;
}

/// Page frame on the stadium background. Centred on tablets, scrolls on phones.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    required this.children,
    this.title,
    this.actions = const [],
    this.overlay,
  });

  final String? title;
  final List<Widget> children;
  final List<Widget> actions;

  /// Drawn over the page without blocking taps, for confetti.
  final Widget? overlay;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomPaint(
      painter: _StadiumPainter(),
      child: SizedBox.expand(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
                      child: Row(
                        children: [
                          if (Navigator.canPop(context))
                            const BackButton(color: Colors.white)
                          else
                            const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              title!,
                              style: headline.copyWith(fontSize: 24),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ...actions,
                        ],
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: children,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (overlay != null)
              Positioned.fill(child: IgnorePointer(child: overlay)),
          ],
        ),
      ),
    ),
  );
}

/// A chunky game button that sinks when pressed.
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.color = gold,
    this.height = 58,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final double height;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final color = enabled ? widget.color : const Color(0xFF6B6F85);
    final edge = Color.lerp(color, Colors.black, .4)!;
    final foreground = color.computeLuminance() > .35 ? ink : Colors.white;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: Container(
          constraints: BoxConstraints(minHeight: widget.height),
          margin: EdgeInsets.only(top: _down ? 4 : 0),
          padding: EdgeInsets.only(bottom: _down ? 2 : 6),
          decoration: BoxDecoration(
            color: edge,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(color, Colors.white, .3)!, color],
              ),
            ),
            child: IconTheme(
              data: IconThemeData(color: foreground, size: 28),
              child: DefaultTextStyle(
                style: TextStyle(
                  fontFamily: displayFont,
                  fontSize: 22,
                  color: foreground,
                ),
                textAlign: TextAlign.center,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A glassy panel with a gold rim.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = 14});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: const Color(0xCC131B4D),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: gold.withValues(alpha: .6), width: 2),
    ),
    child: child,
  );
}
