import 'package:material_ui/material_ui.dart';

import '../sfx.dart';
import '../store.dart';
import '../tour.dart';
import '../theme.dart';
import '../widgets.dart';
import 'club.dart';
import 'league.dart';
import 'market.dart';
import 'parent.dart';
import 'round.dart';
import 'squad.dart';
import 'training.dart';
import 'trophies.dart';
import 'welcome.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final Store store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Where the coach points on the first visit.
  final _coins = GlobalKey(),
      _goal = GlobalKey(),
      _match = GlobalKey(),
      _mock = GlobalKey(),
      _training = GlobalKey(),
      _transfers = GlobalKey(),
      _squad = GlobalKey(),
      _league = GlobalKey(),
      _trophies = GlobalKey(),
      _help = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (!widget.store.toured) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tour());
    }
  }

  Future<void> _tour() async {
    if (!mounted) return;
    await showTour(context, [
      TourStep(
        _coins,
        'Coins',
        'You get 1 coin for every right answer, in every mode. Winning a '
            'match gives 10 more, and a draw 3.',
      ),
      TourStep(
        _goal,
        'Weekly goal',
        'Get $rightForADay or more right on $weeklyGoal days each week to '
            'win bonus coins and special players.',
      ),
      TourStep(
        _match,
        'Match day',
        'Answer questions to score goals and make saves. Win to climb the '
            'league.',
      ),
      TourStep(
        _mock,
        'Cup Final',
        'A practice test with a clock. Once a week, win the cup for bonus '
            'coins.',
      ),
      TourStep(
        _training,
        'Training',
        'Practise maths, English and puzzles with no clock, or test your '
            'times tables.',
      ),
      TourStep(_transfers, 'Transfers', 'Spend your coins on new players.'),
      TourStep(
        _squad,
        'My squad',
        'See every player you own. Your best five play in matches.',
      ),
      TourStep(
        _league,
        'League',
        'See the table. Finish in the top two to move up.',
      ),
      TourStep(_trophies, 'Trophies', 'Your badges and league titles.'),
      TourStep(_help, 'How to play', 'Tap here to hear all this again.'),
    ]);
    await widget.store.setToured();
  }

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
        KeyedSubtree(key: _coins, child: Coins(store.coins)),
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
        const SizedBox(height: 10),
        KeyedSubtree(key: _goal, child: _goalPanel()),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GameButton(
                key: _match,
                color: lime,
                height: 68,
                onPressed: () => _open(
                  season.finished
                      ? LeagueScreen(store: store)
                      : RoundScreen(store: store, kind: RoundKind.match),
                ),
                child: Text(season.finished ? 'Season over!' : 'Match day'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                key: _mock,
                color: gold,
                height: 68,
                onPressed: () =>
                    _open(RoundScreen(store: store, kind: RoundKind.mock)),
                child: Text(
                  store.wonCupThisWeek(DateTime.now())
                      ? 'Mock test'
                      : 'Cup Final',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GameButton(
                key: _training,
                color: sky,
                onPressed: () => _open(TrainingScreen(store: store)),
                child: const Text('Training'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                key: _league,
                color: coral,
                onPressed: () => _open(LeagueScreen(store: store)),
                child: const Text('League'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GameButton(
                key: _transfers,
                onPressed: () => _open(MarketScreen(store: store)),
                child: const Text('Transfers'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                key: _squad,
                color: const Color(0xFF7FE0C3),
                onPressed: () => _open(SquadScreen(store: store)),
                child: const Text('My squad'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GameButton(
                key: _trophies,
                color: const Color(0xFFC9A6FF),
                onPressed: () => _open(TrophiesScreen(store: store)),
                child: const Text('Trophies'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                key: _help,
                color: const Color(0xFFE8ECFF),
                onPressed: _tour,
                child: const Text('How to play'),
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
            TextButton(
              onPressed: () => _open(ParentGate(store: store)),
              child: const Text('Grown-ups'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _goalPanel() {
    final days = widget.store.daysPlayed(DateTime.now());
    return Semantics(
      label: 'Weekly goal: $days of $weeklyGoal days',
      excludeSemantics: true,
      child: Panel(
        padding: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              days >= weeklyGoal ? 'Weekly goal done!  ' : 'This week  ',
              style: body,
            ),
            for (var i = 0; i < weeklyGoal; i++)
              Icon(
                i < days ? Icons.check_circle : Icons.circle_outlined,
                color: i < days ? lime : Colors.white54,
              ),
          ],
        ),
      ),
    );
  }
}
