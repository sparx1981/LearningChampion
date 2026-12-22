import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import 'round.dart';
import 'welcome.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final Store store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _play(RoundKind kind) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoundScreen(store: widget.store, kind: kind),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return Screen(
      title: 'Learning Champion',
      children: [
        Text('Hi ${store.name}!', style: headline),
        const SizedBox(height: 12),
        Card(
          color: ink,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Stat('Coins', store.coins),
                _Stat('Played', store.played),
                _Stat('Wins', store.wins),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _play(RoundKind.training),
          icon: const Icon(Icons.fitness_center),
          label: const Text('Training'),
        ),
        const SizedBox(height: 4),
        const Text('10 quick times tables, like the real check.', style: body),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _play(RoundKind.match),
          icon: const Icon(Icons.sports_soccer),
          label: const Text('Match day'),
        ),
        const SizedBox(height: 4),
        const Text('Right answers score goals and stop theirs.', style: body),
        const SizedBox(height: 32),
        TextButton(
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => WelcomeScreen(store: store)),
          ),
          child: const Text('Change name or age'),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$value',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: gold,
        ),
      ),
      Text(label, style: const TextStyle(color: Colors.white)),
    ],
  );
}
