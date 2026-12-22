import 'package:material_ui/material_ui.dart';

import '../players.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Every player in the club, and the special ones still to win.
class SquadScreen extends StatelessWidget {
  const SquadScreen({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final owned = store.owned;
    final kit = kits[store.kit];
    final players = clubPlayers(owned)..sort((a, b) => b.rating - a.rating);
    final playing = {for (final p in store.squad) p.name};
    final locked = [
      for (final (weeks, p) in specials)
        if (!owned.contains(p.name)) (weeks, p),
    ];
    Widget cards(List<(Player, String)> list, {bool faded = false}) => Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 14,
      children: [
        for (final (player, note) in list)
          SizedBox(
            width: 104,
            child: Column(
              children: [
                Opacity(
                  opacity: faded ? .45 : 1,
                  child: PlayerCard(player: player, kit: kit),
                ),
                const SizedBox(height: 4),
                Text(
                  note,
                  style: body.copyWith(fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
    return Screen(
      title: 'My squad',
      children: [
        Text(
          '${players.length} players',
          style: headline,
          textAlign: TextAlign.center,
        ),
        const Text(
          'Your best five play in matches.',
          style: body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        cards([
          for (final p in players)
            (p, playing.contains(p.name) ? 'In the team' : 'On the bench'),
        ]),
        if (locked.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Special players to win',
            style: headline.copyWith(fontSize: 22, color: gold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          cards([
            for (final (weeks, p) in locked)
              (
                p,
                'Meet your weekly goal $weeks ${weeks == 1 ? 'time' : 'times'}',
              ),
          ], faded: true),
        ],
      ],
    );
  }
}
