import 'package:material_ui/material_ui.dart';

import '../questions.dart';
import '../store.dart';
import '../theme.dart';
import 'club.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.store});

  final Store store;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final _name = TextEditingController(text: widget.store.name);
  late int? _age = widget.store.name == null ? null : widget.store.age;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready => _name.text.trim().isNotEmpty && _age != null;

  Future<void> _next() async {
    await widget.store.savePlayer(_name.text.trim(), _age!);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ClubScreen(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) => Screen(
    children: [
      const Icon(Icons.sports_soccer, size: 96, color: Colors.white),
      Text(
        'LEARNING\nCHAMPION',
        style: headline.copyWith(fontSize: 46, color: gold, height: 1),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 20),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("What's your first name, boss?", style: body),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                filled: true,
                border: OutlineInputBorder(),
                hintText: 'First name',
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            const Text('How old are you?', style: body),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final age in ageGroups)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Semantics(
                        selected: _age == age,
                        child: GameButton(
                          height: 52,
                          color: _age == age ? gold : royal,
                          onPressed: () => setState(() => _age = age),
                          child: FittedBox(child: Text('$age')),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      GameButton(
        color: lime,
        onPressed: _ready ? _next : null,
        child: const Text('Next'),
      ),
    ],
  );
}
