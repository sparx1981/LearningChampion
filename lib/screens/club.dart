import 'package:material_ui/material_ui.dart';

import '../sfx.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';

/// Name the club and choose its kit.
class ClubScreen extends StatefulWidget {
  const ClubScreen({super.key, required this.store});

  final Store store;

  @override
  State<ClubScreen> createState() => _ClubScreenState();
}

class _ClubScreenState extends State<ClubScreen> {
  late final _club = TextEditingController(text: widget.store.clubName);
  late int _kit = widget.store.kit;

  @override
  void dispose() {
    _club.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await widget.store.saveClub(_club.text.trim(), _kit);
    Sfx.play(Sound.whistle);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomeScreen(store: widget.store)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: 'Your club',
    children: [
      Center(
        child: PlayerCard(
          player: widget.store.squad.last,
          kit: kits[_kit],
          width: 140,
        ),
      ),
      const SizedBox(height: 16),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Club name', style: body),
            const SizedBox(height: 8),
            TextField(
              controller: _club,
              maxLength: 18,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                filled: true,
                border: OutlineInputBorder(),
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            const Text('Pick your kit', style: body),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, kit) in kits.indexed)
                  Semantics(
                    button: true,
                    selected: i == _kit,
                    label: '${kit.name} kit',
                    child: GestureDetector(
                      onTap: () => setState(() => _kit = i),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: i == _kit ? Colors.white24 : null,
                          border: Border.all(
                            color: i == _kit ? gold : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: Shirt(kit: kit, size: 50),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      GameButton(
        color: lime,
        onPressed: _club.text.trim().isEmpty ? null : _save,
        child: const Text('Save my club'),
      ),
    ],
  );
}
