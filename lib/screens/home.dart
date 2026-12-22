import 'package:material_ui/material_ui.dart';

import '../sfx.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'club.dart';
import 'league.dart';
import 'market.dart';
import 'round.dart';
import 'trophies.dart';
import 'welcome.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final Store store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Future<void> _toggleSound() async {
    Sfx.muted = !Sfx.muted;
    await widget.store.setMuted(Sfx.muted);
    if (mounted) setState(() {});
  }

  Future<void> _toggleMusic() async {
    await Music.setOff(!Music.off);
    await widget.store.setMusicOff(Music.off);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final season = store.season;
    final squad = store.squad;
    final kit = kits[store.kit];
    return Screen(
      title: store.clubName,
      actions: [
        Coins(store.coins),
        IconButton(
          tooltip: Music.off ? 'Music on' : 'Music off',
          icon: Icon(Music.off ? Icons.music_off : Icons.music_note),
          onPressed: _toggleMusic,
        ),
        IconButton(
          tooltip: Sfx.muted ? 'Sound on' : 'Sound off',
          icon: Icon(Sfx.muted ? Icons.volume_off : Icons.volume_up),
          onPressed: _toggleSound,
        ),
      ],
      children: [
        Text('Hi ${store.name}!', style: headline),
        const SizedBox(height: 4),
        Text(
          '${season.info.name}  •  Team rating ${store.rating}'
          '${store.trophies > 0 ? '  •  🏆 ${store.trophies}' : ''}',
          style: body,
        ),
        const SizedBox(height: 12),
        // Five-a-side formation on a mini pitch.
        Panel(
          padding: 10,
          child: LayoutBuilder(
            builder: (_, box) {
              // Two rows so every button stays on screen on a phone.
              final width = ((box.maxWidth - 16) / 3).clamp(60.0, 92.0);
              Widget row(List<int> places) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final i in places)
                    PlayerCard(player: squad[i], kit: kit, width: width),
                ],
              );
              return Column(
                children: [
                  row([2, 4, 3]),
                  const SizedBox(height: 6),
                  row([1, 0]),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        GameButton(
          color: lime,
          height: 68,
          onPressed: () => _open(
            season.finished
                ? LeagueScreen(store: store)
                : RoundScreen(store: store, kind: RoundKind.match),
          ),
          child: Text(season.finished ? 'Season over!' : 'Match day'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GameButton(
                color: sky,
                onPressed: () =>
                    _open(RoundScreen(store: store, kind: RoundKind.training)),
                child: const Text('Training'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                color: const Color(0xFFC9A6FF),
                onPressed: () => _open(TrophiesScreen(store: store)),
                child: const Text('Trophies'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GameButton(
                onPressed: () => _open(MarketScreen(store: store)),
                child: const Text('Transfers'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                color: coral,
                onPressed: () => _open(LeagueScreen(store: store)),
                child: const Text('League'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: () => _open(ClubScreen(store: store)),
              child: const Text('Change kit'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => WelcomeScreen(store: store)),
              ),
              child: const Text('Change name or age'),
            ),
          ],
        ),
      ],
    );
  }
}
