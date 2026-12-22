import 'package:material_ui/material_ui.dart';

import '../maths.dart';
import '../store.dart';
import '../theme.dart';
import 'round.dart';

/// Choose a mix or a single topic to practise.
class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key, required this.store});

  final Store store;

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  Future<void> _play(RoundKind kind, [Topic? topic]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RoundScreen(store: widget.store, kind: kind, topic: topic),
      ),
    );
    // Levels may have changed.
    if (mounted) setState(() {});
  }

  Widget _topicButton(Topic topic) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: GameButton(
      color: const Color(0xFFE8ECFF),
      onPressed: () => _play(RoundKind.training, topic),
      child: Row(
        children: [
          Expanded(child: Text(topic.label)),
          // Tables are tracked fact by fact, so they have no level.
          if (topic != Topic.tables)
            Semantics(
              label: 'Level ${widget.store.level(topic)}',
              child: Row(
                children: [
                  for (var i = 1; i <= maxLevel; i++)
                    Icon(
                      i <= widget.store.level(topic)
                          ? Icons.star
                          : Icons.star_border,
                      size: 18,
                      color: const Color(0xFFB57B00),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Screen(
    title: 'Training',
    children: [
      GameButton(
        color: lime,
        height: 68,
        onPressed: () => _play(RoundKind.training),
        child: const Text('Mixed practice'),
      ),
      const SizedBox(height: 10),
      GameButton(
        color: sky,
        onPressed: () => _play(RoundKind.speed),
        child: const Text('Times tables speed test'),
      ),
      const SizedBox(height: 16),
      const Text(
        'Or pick one to work on',
        style: body,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 8),
      for (final english in [false, true]) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            english ? 'English' : 'Maths',
            style: headline.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
        ),
        for (final topic in Topic.values.where((t) => t.english == english))
          _topicButton(topic),
      ],
    ],
  );
}
