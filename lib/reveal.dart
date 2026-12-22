import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'players.dart';
import 'theme.dart';
import 'widgets.dart';

/// Full-screen card flip for a new signing.
Future<void> revealSigning(BuildContext context, Player player, Kit kit) =>
    showGeneralDialog<void>(
      context: context,
      barrierColor: const Color(0xEE070B24),
      pageBuilder: (context, _, _) => Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(child: Confetti(delay: .35)),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1400),
                    curve: Curves.easeOutBack,
                    builder: (context, t, _) {
                      // One and a half turns, ending face up.
                      final angle = (1 - t) * 3 * pi;
                      final front = cos(angle) >= 0;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'NEW SIGNING!',
                            style: headline.copyWith(fontSize: 40, color: gold),
                          ),
                          const SizedBox(height: 20),
                          Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, .0012)
                              ..rotateY(front ? angle : angle + pi)
                              ..scaleByDouble(.5 + t * .5, .5 + t * .5, 1, 1),
                            child: front
                                ? PlayerCard(
                                    player: player,
                                    kit: kit,
                                    width: 220,
                                  )
                                : const _CardBack(),
                          ),
                          const SizedBox(height: 28),
                          SizedBox(
                            width: 220,
                            child: GameButton(
                              color: lime,
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Brilliant!'),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) => Container(
    width: 220,
    height: 296,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      gradient: const LinearGradient(colors: [royal, night]),
      border: Border.all(color: gold, width: 5),
    ),
    child: const Icon(Icons.sports_soccer, size: 110, color: gold),
  );
}
