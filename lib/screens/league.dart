import 'package:material_ui/material_ui.dart';

import '../league.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class LeagueScreen extends StatefulWidget {
  const LeagueScreen({super.key, required this.store});

  final Store store;

  @override
  State<LeagueScreen> createState() => _LeagueScreenState();
}

class _LeagueScreenState extends State<LeagueScreen> {
  Future<void> _nextSeason() async {
    await widget.store.startNextSeason();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final season = store.season;
    final place = season.position;
    final top = season.division == divisions.length - 1;
    Widget cell(String text, {double width = 30, TextStyle? style}) => SizedBox(
      width: width,
      child: Text(text, style: style ?? body, textAlign: TextAlign.center),
    );
    return Screen(
      title: season.info.name,
      overlay: season.finished && place <= promotionPlaces
          ? const Confetti()
          : null,
      children: [
        Text(
          !season.finished
              ? 'Match ${season.round + 1} of $roundsPerSeason. Finish in the '
                    'top $promotionPlaces to ${top ? 'shine' : 'go up'}!'
              : place == 1
              ? '🏆 CHAMPIONS! 🏆'
              : place <= promotionPlaces && !top
              ? 'Promoted! You came 2nd.'
              : 'Season over. You came ${_ordinal(place)}. Go again!',
          style: season.finished ? headline.copyWith(color: gold) : body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Panel(
          padding: 8,
          child: Column(
            children: [
              Row(
                children: [
                  cell('', width: 24),
                  const Expanded(child: Text('Team', style: body)),
                  cell('P'),
                  cell('W'),
                  cell('GD', width: 36),
                  cell('Pts', width: 36),
                ],
              ),
              for (final (i, row) in season.table.indexed)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: row.team == 0 ? gold.withValues(alpha: .28) : null,
                    border: i == promotionPlaces - 1
                        ? const Border(
                            bottom: BorderSide(color: lime, width: 2),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      cell('${i + 1}', width: 24),
                      Expanded(
                        child: Text(
                          season.nameOf(row.team, store.clubName),
                          style: body,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      cell('${row.played}'),
                      cell('${row.stats[0]}'),
                      cell('${row.goalDifference}', width: 36),
                      cell(
                        '${row.points}',
                        width: 36,
                        style: body.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (season.finished)
          GameButton(
            color: lime,
            onPressed: _nextSeason,
            child: const Text('Start next season'),
          )
        else
          Text(
            'Next up: ${season.nameOf(season.opponent, store.clubName)} '
            '(rating ${season.ratingOf(season.opponent)})',
            style: body,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  String _ordinal(int n) => switch (n) {
    1 => '1st',
    2 => '2nd',
    3 => '3rd',
    _ => '${n}th',
  };
}
