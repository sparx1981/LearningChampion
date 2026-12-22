import 'dart:math';

class Division {
  const Division(this.name, this.rivals, this.rating);

  final String name;
  final List<String> rivals;

  /// Typical strength of a rival in this division.
  final int rating;
}

const divisions = [
  Division('Sunday League', [
    'Puddle Rovers',
    'Muddy Boots',
    'Park Lane Pigeons',
    'Biscuit United',
    'Wobbly Wanderers',
  ], 50),
  Division('Town League', [
    'Riverside Rockets',
    'Clocktower City',
    'Harbour Hornets',
    'Maple Athletic',
    'Castle Comets',
  ], 62),
  Division('National League', [
    'Northern Knights',
    'Coastline FC',
    'Iron Valley',
    'Royal Foxes',
    'Thunder Town',
  ], 74),
  Division('Champions Cup', [
    'Galaxy Stars',
    'Golden Lions',
    'Dynamo Dragons',
    'Sky City',
    'Legends XI',
  ], 82),
];

const teamCount = 6;
const roundsPerSeason = teamCount - 1;
const promotionPlaces = 2;

/// Team 0 is the player's club.
class TableRow {
  TableRow(this.team, [List<int>? stats]) : stats = stats ?? List.filled(6, 0);

  final int team;

  /// won, drawn, lost, goals for, goals against, points
  final List<int> stats;

  int get played => stats[0] + stats[1] + stats[2];
  int get goalDifference => stats[3] - stats[4];
  int get points => stats[5];

  void add(int scored, int conceded) {
    stats[scored > conceded
        ? 0
        : scored == conceded
        ? 1
        : 2]++;
    stats[3] += scored;
    stats[4] += conceded;
    stats[5] += scored > conceded
        ? 3
        : scored == conceded
        ? 1
        : 0;
  }
}

/// Who plays whom in a round: everyone meets once per season.
List<(int, int)> fixtures(int round) {
  final others = [for (var i = 1; i < teamCount; i++) i];
  final shift = round % others.length;
  final turned = [...others.skip(shift), ...others.take(shift)];
  return [(0, turned[0]), (turned[1], turned[4]), (turned[2], turned[3])];
}

class Season {
  Season({this.division = 0, this.round = 0, List<TableRow>? rows})
    : rows = rows ?? [for (var i = 0; i < teamCount; i++) TableRow(i)];

  factory Season.fromJson(Map<String, dynamic> json) => Season(
    division: json['division'] as int,
    round: json['round'] as int,
    rows: [
      for (final (i, stats) in (json['rows'] as List).indexed)
        TableRow(i, List<int>.from(stats as List)),
    ],
  );

  final int division;
  int round;
  final List<TableRow> rows;

  Map<String, dynamic> toJson() => {
    'division': division,
    'round': round,
    'rows': [for (final row in rows) row.stats],
  };

  bool get finished => round >= roundsPerSeason;
  Division get info => divisions[division];
  int get opponent => fixtures(round).first.$2;
  String nameOf(int team, String club) =>
      team == 0 ? club : info.rivals[team - 1];
  int ratingOf(int team) => info.rating + (team - 3) * 2;

  List<TableRow> get table => [...rows]
    ..sort((a, b) {
      if (a.points != b.points) return b.points - a.points;
      if (a.goalDifference != b.goalDifference) {
        return b.goalDifference - a.goalDifference;
      }
      if (a.stats[3] != b.stats[3]) return b.stats[3] - a.stats[3];
      return a.team - b.team;
    });

  int get position => table.indexWhere((r) => r.team == 0) + 1;

  /// Records your score and plays the other two matches.
  void playRound(int scored, int conceded, Random random) {
    for (final (home, away) in fixtures(round)) {
      var a = scored, b = conceded;
      if (home != 0) {
        final edge = ratingOf(home) - ratingOf(away);
        a = _goals(random, edge);
        b = _goals(random, -edge);
      }
      rows[home].add(a, b);
      rows[away].add(b, a);
    }
    round++;
  }

  static int _goals(Random random, int edge) =>
      (random.nextInt(4) + (random.nextInt(20) < edge ? 1 : 0)).clamp(0, 5);

  /// The season that follows: top two go up, nobody goes down.
  Season next() => Season(
    division: position <= promotionPlaces
        ? min(division + 1, divisions.length - 1)
        : division,
  );
}
