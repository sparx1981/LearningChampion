import 'package:material_ui/material_ui.dart';

import '../questions.dart';
import '../store.dart';
import '../theme.dart';
import 'home.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.store});

  final Store store;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  int? _age;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready => _name.text.trim().isNotEmpty && _age != null;

  Future<void> _start() async {
    await widget.store.savePlayer(_name.text.trim(), _age!);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomeScreen(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) => Screen(
    children: [
      const Icon(Icons.sports_soccer, size: 88, color: pitch),
      const SizedBox(height: 8),
      const Text(
        'Learning Champion',
        style: headline,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      const Text("What's your first name, boss?", style: body),
      const SizedBox(height: 8),
      TextField(
        controller: _name,
        maxLength: 20,
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(fontSize: 22),
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          hintText: 'First name',
          counterText: '',
        ),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 20),
      const Text('How old are you?', style: body),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final age in ageGroups)
            ChoiceChip(
              label: Text('$age', style: const TextStyle(fontSize: 22)),
              selected: _age == age,
              onSelected: (_) => setState(() => _age = age),
            ),
        ],
      ),
      const SizedBox(height: 28),
      FilledButton(
        onPressed: _ready ? _start : null,
        child: const Text('Start my career'),
      ),
    ],
  );
}
