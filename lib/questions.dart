import 'dart:math';

import 'maths.dart';

/// One question, answered on the number pad or by picking a choice.
class Question {
  const Question({
    required this.topic,
    required this.prompt,
    required this.answer,
    required this.explanation,
    this.choices,
    this.fact,
    this.passage,
    this.id,
    this.kind,
    this.row,
    this.drawn = false,
    this.unfold,
  });

  final Topic topic;
  final String prompt;
  final String answer;
  final String explanation;

  /// Null when the answer is typed.
  final List<String>? choices;

  /// The times table fact being practised, if this is one.
  final (int, int)? fact;

  /// A story to read first.
  final String? passage;

  /// Which bank entry this came from, so fresh ones can be chosen first.
  final String? id;

  /// The kind of puzzle, for showing a worked example first.
  final String? kind;

  /// Pictures shown with the question.
  final List<String>? row;

  /// Whether the choices are picture codes.
  final bool drawn;

  /// The folds and punched holes, as 'lt:1.2,3.3', for showing the unfolding.
  final String? unfold;

  /// Tells two questions apart, even when the wording matches.
  String get key => '$prompt|$answer|$passage|$row';
}

String factKeyFor(int a, int b) => '${min(a, b)}x${max(a, b)}';

const ageGroups = [7, 8, 9, 10, 11, 12];

/// Tables practised at each age. The Year 4 check covers 2 to 12.
List<int> tablesForAge(int age) => switch (age) {
  7 => [2, 3, 5, 10],
  8 => [2, 3, 4, 5, 8, 10],
  _ => [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
};

/// Picks [count] different facts, favouring ones with a high miss weight.
List<(int, int)> pickFacts(
  int age,
  int count,
  Map<String, int> weights,
  Random random,
) {
  final pool = <String, (int, int)>{};
  for (final table in tablesForAge(age)) {
    for (var other = 2; other <= 12; other++) {
      pool[factKeyFor(table, other)] = (table, other);
    }
  }
  final chosen = <(int, int)>[];
  while (chosen.length < count && pool.isNotEmpty) {
    final total = pool.keys.fold(
      0,
      (sum, k) => sum + 1 + (weights[k] ?? 0) * 3,
    );
    var roll = random.nextInt(total);
    final key = pool.keys.firstWhere((k) {
      roll -= 1 + (weights[k] ?? 0) * 3;
      return roll < 0;
    });
    final (table, other) = pool.remove(key)!;
    chosen.add(random.nextBool() ? (table, other) : (other, table));
  }
  return chosen;
}

Question _table(int a, int b, String prompt, int answer, String explanation) =>
    Question(
      topic: Topic.tables,
      fact: (a, b),
      prompt: prompt,
      answer: '$answer',
      explanation: explanation,
    );

Question trainingQuestion(int a, int b) => _table(
  a,
  b,
  '$a × $b',
  a * b,
  '$a × $b means $a groups of $b, which makes ${a * b}.',
);

// Player names are real; every number in these stories is made up.
const _players = ['Saka', 'Kane', 'Bellingham', 'Foden', 'Russo', 'Toone'];

Question matchQuestion(int a, int b, Random random) {
  final name = _players[random.nextInt(_players.length)];
  final total = a * b;
  return switch (random.nextInt(4)) {
    0 => _table(
      a,
      b,
      '$name takes $b shots in each of $a practice games. '
          'How many shots is that?',
      total,
      '$a games × $b shots = $total shots.',
    ),
    1 => _table(
      a,
      b,
      'A stand has $a rows. Each row has $b fans waving at $name. '
          'How many fans are there?',
      total,
      '$a rows × $b fans = $total fans.',
    ),
    2 => _table(
      a,
      b,
      '$name shares $total footballs equally between $a teams. '
          'How many does each team get?',
      b,
      '$total ÷ $a = $b, because $a × $b = $total.',
    ),
    _ => _table(
      a,
      b,
      '$name\'s fan club packs $a boxes with $b scarves in each. '
          'How many scarves are there?',
      total,
      '$a boxes × $b scarves = $total scarves.',
    ),
  };
}
