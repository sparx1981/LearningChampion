/// The squad is five-a-side.
enum Position {
  goalkeeper('GK'),
  defender('DEF'),
  midfielder('MID'),
  forward('FWD');

  const Position(this.label);

  final String label;
}

const squadShape = [
  Position.goalkeeper,
  Position.defender,
  Position.midfielder,
  Position.midfielder,
  Position.forward,
];

/// Ratings and prices are made up for the game.
class Player {
  const Player(this.name, this.position, this.rating, this.price, this.number);

  final String name;
  final Position position;
  final int rating;
  final int price;
  final int number;
}

/// Invented youth players everyone starts with.
const starters = [
  Player('Sticky Sam', Position.goalkeeper, 50, 0, 1),
  Player('Big Ben', Position.defender, 50, 0, 4),
  Player('Nippy Nia', Position.midfielder, 50, 0, 6),
  Player('Twisty Tom', Position.midfielder, 50, 0, 8),
  Player('Lucky Lee', Position.forward, 50, 0, 9),
];

/// Invented stars who cannot be bought. Each joins after that many weeks of
/// meeting the learning goal.
const specials = [
  (1, Player('Blaze', Position.forward, 86, 0, 11)),
  (3, Player('Comet', Position.midfielder, 89, 0, 7)),
  (6, Player('Titan', Position.goalkeeper, 92, 0, 1)),
  (10, Player('Maestro', Position.midfielder, 95, 0, 10)),
];

const transferMarket = [
  Player('Ramsdale', Position.goalkeeper, 68, 50, 13),
  Player('Hampton', Position.goalkeeper, 81, 130, 1),
  Player('Pickford', Position.goalkeeper, 84, 170, 1),
  Player('Konsa', Position.defender, 70, 55, 2),
  Player('Guéhi', Position.defender, 80, 120, 6),
  Player('Bronze', Position.defender, 83, 160, 2),
  Player('Williamson', Position.defender, 86, 200, 6),
  Player('Mainoo', Position.midfielder, 72, 65, 26),
  Player('Toone', Position.midfielder, 79, 110, 10),
  Player('Palmer', Position.midfielder, 85, 190, 20),
  Player('Foden', Position.midfielder, 86, 200, 11),
  Player('Rice', Position.midfielder, 87, 220, 4),
  Player('Bellingham', Position.midfielder, 90, 280, 10),
  Player('Watkins', Position.forward, 74, 80, 19),
  Player('Russo', Position.forward, 85, 190, 23),
  Player('Saka', Position.forward, 88, 240, 7),
  Player('Kane', Position.forward, 91, 300, 9),
];

/// Every player in the club.
List<Player> clubPlayers(Set<String> owned) => [
  ...starters,
  ...transferMarket.where((p) => owned.contains(p.name)),
  for (final (_, p) in specials)
    if (owned.contains(p.name)) p,
];

/// The best player you own for each place in the team.
List<Player> bestSquad(Set<String> owned) {
  final available = clubPlayers(owned)..sort((a, b) => b.rating - a.rating);
  return [
    for (final position in squadShape)
      () {
        final pick = available.firstWhere((p) => p.position == position);
        available.remove(pick);
        return pick;
      }(),
  ];
}

int teamRating(List<Player> squad) =>
    (squad.fold(0, (sum, p) => sum + p.rating) / squad.length).round();

/// Mistakes a stronger team's keeper rescues while defending.
int starSaves(int mine, int theirs) => mine >= theirs + 12
    ? 2
    : mine >= theirs + 5
    ? 1
    : 0;
