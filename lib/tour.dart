import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// One thing on screen for the coach to explain.
class TourStep {
  const TourStep(this.target, this.title, this.text);

  final GlobalKey target;
  final String title;
  final String text;
}

/// Spotlights each step in turn. Can be skipped at any time.
Future<void> showTour(BuildContext context, List<TourStep> steps) =>
    showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      pageBuilder: (_, _, _) => _Tour(steps),
    );

class _Tour extends StatefulWidget {
  const _Tour(this.steps);

  final List<TourStep> steps;

  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> {
  int _at = 0;
  Rect? _spot;

  @override
  void initState() {
    super.initState();
    _show();
  }

  /// Scrolls the target into view, then measures it.
  void _show() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final target = widget.steps[_at].target.currentContext;
      if (target == null) return;
      await Scrollable.ensureVisible(target, alignment: .5);
      if (!mounted || !target.mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !target.mounted) return;
        final box = target.findRenderObject()! as RenderBox;
        setState(() => _spot = box.localToGlobal(Offset.zero) & box.size);
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  void _next() {
    if (_at + 1 == widget.steps.length) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _at++);
    _show();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_at];
    final spot = _spot?.inflate(8);
    final height = MediaQuery.sizeOf(context).height;
    // The bubble sits on whichever side of the spotlight has more room.
    final below = spot == null || spot.center.dy < height / 2;
    final last = _at + 1 == widget.steps.length;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _Spotlight(spot))),
          Positioned(
            left: 16,
            right: 16,
            top: below ? max(24, (spot?.bottom ?? height / 3) + 12) : null,
            bottom: below ? null : height - spot.top + 12,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: royal,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: gold, width: 3),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: gold,
                              child: Icon(Icons.sports, color: ink),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                step.title,
                                style: headline.copyWith(fontSize: 22),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(step.text, style: body),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (!last)
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Skip'),
                              ),
                            const Spacer(),
                            FilledButton(
                              onPressed: _next,
                              child: Text(last ? 'Got it!' : 'Next'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dims everything except [spot].
class _Spotlight extends CustomPainter {
  const _Spotlight(this.spot);

  final Rect? spot;

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Path()..addRect(Offset.zero & size);
    final spot = this.spot;
    if (spot == null) {
      canvas.drawPath(dim, Paint()..color = const Color(0xCC000000));
      return;
    }
    final hole = RRect.fromRectAndRadius(spot, const Radius.circular(20));
    dim
      ..addRRect(hole)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(dim, Paint()..color = const Color(0xCC000000));
    canvas.drawRRect(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = gold,
    );
  }

  @override
  bool shouldRepaint(_Spotlight oldDelegate) => oldDelegate.spot != spot;
}
