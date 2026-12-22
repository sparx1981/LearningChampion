/// Reasoning puzzles: codes, letter patterns, word links, picture patterns and
/// turning shapes. Pictures are described as short strings, drawn by
/// `figures.dart`.
library;

import 'dart:math';

import 'english.dart';
import 'maths.dart';
import 'puzzle_words.dart';
import 'questions.dart';
import 'spatial.dart';

const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _alphabetLine = 'A B C D E F G H I J K L M N O P Q R S T U V W X Y Z';

const _codeWords = [
  ['CAT', 'DOG', 'HAT', 'PEN', 'CUP', 'SUN', 'MAP', 'BUS', 'NET', 'WIN'],
  ['GOAL', 'BALL', 'TEAM', 'KICK', 'PASS', 'SHOT', 'BOOT', 'COIN', 'FLAG'],
  ['PITCH', 'SCORE', 'MATCH', 'COACH', 'CROWD', 'SHIRT', 'TRAIN', 'FIELD'],
];

/// Picture shapes, in the order used by the codes.
const shapeNames = [
  'circle',
  'square',
  'triangle',
  'star',
  'arrow',
  'pentagon',
];
const fillNames = ['empty', 'striped', 'solid'];
const arrowShape = 4;

/// [shape], [fill], how many, and how many eighth turns.
String figure(int shape, int fill, int count, [int turn = 0]) =>
    'f:$shape:$fill:$count:${shape == arrowShape ? turn % 8 : 0}';

/// Letters moved along the alphabet, wrapping round from Z to A.
String shiftWord(String word, List<int> shifts) => [
  for (var i = 0; i < word.length; i++)
    alphabet[(alphabet.indexOf(word[i]) + shifts[i % shifts.length]) % 26],
].join();

typedef Cells = List<(int, int)>;

/// Moves the shape against the top left corner, in a fixed order.
Cells tidy(Iterable<(int, int)> cells) {
  final left = cells.map((c) => c.$1).reduce(min);
  final top = cells.map((c) => c.$2).reduce(min);
  return [for (final (x, y) in cells) (x - left, y - top)]
    ..sort((a, b) => a.$2 != b.$2 ? a.$2 - b.$2 : a.$1 - b.$1);
}

Cells turned(Cells cells, [int quarters = 1]) {
  var out = cells;
  for (var i = 0; i < quarters % 4; i++) {
    out = tidy([for (final (x, y) in out) (-y, x)]);
  }
  return out;
}

Cells mirrored(Cells cells) => tidy([for (final (x, y) in cells) (-x, y)]);

String gridCode(Cells cells) =>
    'g:${cells.map((c) => '${c.$1}.${c.$2}').join(',')}';

/// A shape that looks different after every turn, and whose mirror image can't
/// be made by turning it.
Cells oddShape(int size, Random random) {
  while (true) {
    final cells = {(0, 0)};
    while (cells.length < size) {
      final (x, y) = cells.elementAt(random.nextInt(cells.length));
      cells.add(
        [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)][random.nextInt(4)],
      );
    }
    final shape = tidy(cells);
    final views = {
      for (var q = 0; q < 4; q++) ...[
        gridCode(turned(shape, q)),
        gridCode(turned(mirrored(shape), q)),
      ],
    };
    if (views.length == 8) return shape;
  }
}

Question reasoningQuestion(
  Topic topic,
  int level,
  Random random, [
  List<String> seen = const [],
]) {
  final make = _Puzzler(topic, level.clamp(1, maxLevel), random, seen);
  return switch (topic) {
    Topic.codes => random.nextBool() ? make.shiftCode() : make.sumCode(),
    Topic.letters => make.letters(),
    Topic.wordPuzzles => random.nextBool() ? make.analogy() : make.oddWord(),
    Topic.pictures =>
      random.nextBool() ? make.nextPicture() : make.oddPicture(),
    Topic.turning => random.nextBool() ? make.turn() : make.mirror(),
    Topic.folding => make.fold(),
    Topic.nets => level < 3 ? make.netFold() : make.netCube(),
    _ => throw ArgumentError('$topic is not a reasoning puzzle'),
  };
}

class _Puzzler {
  _Puzzler(this.topic, this.level, this.random, this.seen);

  final Topic topic;
  final int level;
  final Random random;
  final List<String> seen;

  int between(int low, int high) => low + random.nextInt(high - low + 1);
  T pick<T>(List<T> from) => from[random.nextInt(from.length)];

  Question make(
    String kind,
    String prompt,
    String answer,
    List<String> wrong,
    String explanation, {
    List<String>? row,
    bool drawn = false,
    String? id,
    String? unfold,
  }) {
    final others = (wrong.toSet()..remove(answer)).toList()..shuffle(random);
    return Question(
      topic: topic,
      kind: kind,
      prompt: prompt,
      answer: answer,
      choices: [answer, ...others.take(3)]..shuffle(random),
      explanation: explanation,
      row: row,
      drawn: drawn,
      id: id,
      unfold: unfold,
    );
  }

  Question shiftCode() {
    final bank = _codeWords[level == 1 ? 0 : (level < 4 ? 1 : 2)];
    final words = [...bank]..shuffle(random);
    final example = words[0], word = words[1];
    final shifts = switch (level) {
      1 => [1],
      2 => [
        pick([2, -1]),
      ],
      3 => [
        pick([3, -2]),
      ],
      _ => pick([
        [1, -1],
        [2, -2],
        [1, 2, 3, 4, 5],
      ]),
    };
    final rule = shifts.length == 1
        ? 'Each letter moves ${shifts.first.abs()} '
              '${shifts.first > 0 ? 'forward' : 'back'} in the alphabet.'
        : shifts.length == 2
        ? 'The letters move ${shifts.first} forward, then ${shifts.first} '
              'back, taking turns.'
        : 'The first letter moves 1 forward, the next 2, then 3, and so on.';
    final coded = shiftWord(example, shifts);
    // At level 3 the code is turned back into a word.
    if (level == 3) {
      return make(
        'shift',
        'If $example is written as $coded, what does '
            '${shiftWord(word, shifts)} mean?\n\n$_alphabetLine',
        word,
        words.sublist(2),
        '$rule So go the other way to read it: $word.',
      );
    }
    final answer = shiftWord(word, shifts);
    return make(
      'shift',
      'If $example is written as $coded, how is $word written?'
          '\n\n$_alphabetLine',
      answer,
      [
        shiftWord(word, [for (final s in shifts) s + 1]),
        shiftWord(word, [for (final s in shifts) -s]),
        shiftWord(word, [for (final s in shifts) s - 1]),
        shiftWord(answer, [1, 0, 0, 0, 0]),
        shiftWord(answer, [0, 0, 1, 0, 0]),
      ],
      '$rule $word becomes $answer.',
    );
  }

  Question sumCode() {
    final (x, y, z) = (between(2, 9), between(2, 9), between(1, 3));
    final (sum, value, values) = switch (level) {
      1 => ('A + B', x + y, [x, y]),
      2 => ('A − B', x, [x + y, y]),
      3 => ('A + B − C', x + y - z, [x, y, z]),
      _ => ('A × B − C', x * y - z, [x, y, z]),
    };
    // Other letters get different numbers, so only one letter can be right.
    final used = {value, ...values};
    final decoys = <int>[];
    while (decoys.length < 3) {
      final n = max(1, value + between(-6, 6));
      if (used.add(n)) decoys.add(n);
    }
    const names = ['A', 'B', 'C', 'D', 'E', 'F', 'G'];
    final spots = ['D', 'E', 'F', 'G']..shuffle(random);
    final key = {
      for (var i = 0; i < values.length; i++) names[i]: values[i],
      spots[0]: value,
      for (var i = 0; i < 3; i++) spots[i + 1]: decoys[i],
    };
    final shown = [
      for (final n in names)
        if (key.containsKey(n)) '$n\u00a0=\u00a0${key[n]}',
    ].join(',   ');
    return make(
      'sum',
      '$shown\n\nWork out $sum. Which letter is the answer?',
      spots[0],
      spots.sublist(1),
      'Swap the letters for numbers. $sum makes $value, which is ${spots[0]}.',
    );
  }

  Question letters() {
    final start = between(0, 25);
    final gap = between(1, 4);
    // How far each of the two letters has moved by the nth pair.
    final (
      int Function(int) first,
      int Function(int) second,
      String why,
    ) = switch (level) {
      1 => (
        (n) => 2 * n,
        (n) => 2 * n,
        'Both letters jump forward 2 each time.',
      ),
      2 => (
        (n) => 3 * n,
        (n) => 3 * n,
        'Both letters jump forward 3 each time.',
      ),
      3 => (
        (n) => 2 * n,
        (n) => -n,
        'The first letter goes forward 2, the second goes back 1.',
      ),
      _ => (
        (n) => n * (n + 1) ~/ 2,
        (n) => -2 * n,
        'The first letter jumps 1, then 2, then 3. The second goes back 2.',
      ),
    };
    String pair(int n, [int a = 0, int b = 0]) =>
        alphabet[(start + first(n) + a) % 26] +
        alphabet[(start + gap + second(n) + b) % 26];
    return make(
      'letters',
      'What comes next?\n${[for (var n = 0; n < 4; n++) pair(n)].join('   ')}'
          '   ?\n\n$_alphabetLine',
      pair(4),
      [pair(4, 1, 0), pair(4, 0, 1), pair(4, -1, 0), pair(4, 0, -1)],
      why,
    );
  }

  Question analogy() {
    String id((String, String) e) => 'link:${e.$1}';
    final entry = fresh(analogies[level - 1], id, seen, random).single;
    final (words, choices) = entry;
    final [a, b, c] = words.split(' ');
    final options = choices.split(' ');
    return make(
      'analogy',
      '"$a" is to "$b" as "$c" is to …',
      options.first,
      options.sublist(1),
      '"$a" goes with "$b" in the same way that "$c" goes with '
          '"${options.first}".',
      id: id(entry),
    );
  }

  Question oddWord() {
    String id((String, String) e) => 'odd:${e.$1}';
    final entry = fresh(oddWords[level - 1], id, seen, random).single;
    final (words, why) = entry;
    final options = words.split(' ');
    return make(
      'oddWord',
      'Which word is the odd one out?',
      options.first,
      options.sublist(1),
      why,
      id: id(entry),
    );
  }

  Question nextPicture() {
    final shape = pick([0, 1, 2, 3, 5]);
    final other = pick([0, 1, 2, 3, 5]..remove(shape));
    final fill = random.nextInt(3);
    final turn = random.nextInt(8);
    final String why;
    final (int, int, int, int) Function(int) at;
    switch (level) {
      case 1:
        final down = random.nextBool();
        at = (i) => (shape, fill, down ? 4 - i : i + 1, 0);
        why = 'There is one ${down ? 'fewer' : 'more'} shape each time.';
      case 2:
        if (random.nextBool()) {
          at = (i) => (i.isEven ? shape : other, fill, 1, 0);
          why = 'The two shapes take turns.';
        } else {
          at = (i) => (arrowShape, fill, 1, turn + 2 * i);
          why = 'The arrow makes a quarter turn each time.';
        }
      case 3:
        at = (i) => (shape, i.isEven ? 0 : 2, i + 1, 0);
        why = 'One more shape each time, and empty and solid take turns.';
      default:
        at = (i) => (arrowShape, i % 3, i.isEven ? 1 : 2, turn + 3 * i);
        why =
            'The arrow turns three eighths each time, the filling goes empty, '
            'striped, solid, and there are one then two.';
    }
    String code((int, int, int, int) f) => figure(f.$1, f.$2, f.$3, f.$4);
    final (s, f, n, t) = at(3);
    return make(
      'next',
      'Which picture comes next?',
      code((s, f, n, t)),
      [
        code((s, (f + 1) % 3, n, t)),
        code((s, f, n % 4 + 1, t)),
        s == arrowShape
            ? code((s, f, n, t + 2))
            : code((s == shape ? other : shape, f, n, t)),
        code((s, (f + 2) % 3, n, t)),
      ],
      why,
      row: [for (var i = 0; i < 3; i++) code(at(i))],
      drawn: true,
    );
  }

  Question oddPicture() {
    // Three pictures share the thing being tested and one does not. The other
    // features are split two and two, so they can't single anything out.
    final shapes = [0, 1, 2, 3, 5]..shuffle(random);
    final fills = [0, 1, 2]..shuffle(random);
    final counts = [1, 2, 3, 4]..shuffle(random);
    final turns = random.nextInt(8);
    const first = [0, 0, 1, 1], second = [0, 1, 0, 1];
    final at = random.nextInt(4);
    int tested(List<int> from, int i) => i == at ? from[1] : from[0];
    final codes = [
      for (var i = 0; i < 4; i++)
        switch (level) {
          1 => figure(tested(shapes, i), fills[first[i]], counts[second[i]]),
          2 => figure(shapes[first[i]], tested(fills, i), counts[second[i]]),
          3 => figure(shapes[first[i]], fills[second[i]], tested(counts, i)),
          _ => figure(
            arrowShape,
            fills[first[i]],
            counts[second[i]],
            turns + (i == at ? 2 : 0),
          ),
        },
    ];
    return make(
      'oddPicture',
      'Which picture is the odd one out?',
      codes[at],
      codes,
      'The other three all have the same '
          '${['shape', 'filling', 'number of shapes', 'arrow direction'][level - 1]}.',
      drawn: true,
    );
  }

  Question turn() {
    final shape = oddShape(level == 1 ? 4 : (level < 4 ? 5 : 6), random);
    final quarters = level == 1 ? pick([1, 3]) : between(1, 3);
    return make(
      'turn',
      'Which one is this shape turned round?',
      gridCode(turned(shape, quarters)),
      // Flipped copies can never be turned to match.
      [for (var q = 0; q < 4; q++) gridCode(turned(mirrored(shape), q))],
      'Turn your head or the screen: only this one is the same shape. The '
          'others are flipped over.',
      row: [gridCode(shape)],
      drawn: true,
    );
  }

  Question fold() {
    final count = switch (level) {
      1 => 1,
      2 => between(1, 2),
      3 => 2,
      _ => between(2, 3),
    };
    // Folds alternate, or go the same way twice, while the paper is wide enough.
    var folds = '';
    var paper = fullPaper;
    while (folds.length < count) {
      final side = pick([
        if (paper.w > 1) ...['l', 'r'],
        if (paper.h > 1) ...['t', 'b'],
      ]);
      folds += side;
      paper = folded(paper, side);
    }
    final most = min(paper.w * paper.h, level == 1 ? 1 : (count == 3 ? 1 : 2));
    final punch = level == 1 ? 1 : between(1, most);
    final spots = [
      for (var x = paper.x; x < paper.x + paper.w; x++)
        for (var y = paper.y; y < paper.y + paper.h; y++) (x, y),
    ]..shuffle(random);
    final holes = spots.take(punch).toList();
    final open = unfolded(folds, holes);
    String sheet(Set<(int, int)> h) => 'p:${holeText(h)}';
    final answer = sheet(open);
    // The mistakes a child might make.
    final wrong = <String>{
      sheet(holes.toSet()),
      sheet({for (final (x, y) in open) (paperCells - 1 - x, y)}),
      sheet({for (final (x, y) in open) (x, paperCells - 1 - y)}),
      sheet(unfolded(folds.substring(folds.length - 1), holes)),
      // Copied across without being flipped.
      sheet({
        for (final (x, y) in holes) ...[
          (x, y),
          ((x + 2) % paperCells, y),
          if (count > 1) (x, (y + 2) % paperCells),
        ],
      }),
    }..remove(answer);
    while (wrong.length < 3) {
      final extra = (random.nextInt(paperCells), random.nextInt(paperCells));
      final other = open.contains(extra)
          ? open.difference({extra})
          : {...open, extra};
      if (other.isNotEmpty) wrong.add(sheet(other));
    }
    final steps = foldSteps(folds);
    String step(Paper p, String side, [List<(int, int)> h = const []]) =>
        'q:${p.x}.${p.y}.${p.w}.${p.h}:$side:${holeText(h)}';
    return make(
      'fold',
      'The paper is folded, then punched. What does it look like opened out?',
      answer,
      wrong.toList(),
      'Open one fold at a time. Each hole appears again, the same distance the '
          'other side of the fold.',
      row: [
        for (var i = 0; i < folds.length; i++) step(steps[i], folds[i]),
        step(paper, '-', holes),
      ],
      drawn: true,
      unfold: '$folds:${holeText(holes)}',
    );
  }

  /// A net that does, or does not, fold into a cube.
  Cells net({required bool cube, bool obvious = false}) {
    while (true) {
      final cells = randomNet(random);
      if ((foldCube(cells) != null) != cube) continue;
      // The easy wrong ones have a 2 by 2 block or a long straight run.
      if (!cube && obvious != (hasBlock(cells) || longest(cells) > 4)) continue;
      return cells;
    }
  }

  Question netFold() {
    final right = gridCode(net(cube: true));
    final wrong = <String>{};
    while (wrong.length < 3) {
      wrong.add(gridCode(net(cube: false, obvious: level == 1)));
    }
    return make(
      'netFold',
      'Which one can be folded up to make a cube?',
      right,
      wrong.toList(),
      'Fold the others and two squares land on the same side, so one side is '
          'left open.',
      drawn: true,
    );
  }

  Question netCube() {
    final cells = net(cube: true);
    final faces = foldCube(cells)!;
    final marks = [0, 1, 2, 3, 4, 5]..shuffle(random);
    // Views are chosen by square, then drawn with that square's mark.
    final views = [
      for (var t = 0; t < 6; t++)
        for (var f = 0; f < 6; f++)
          for (var r = 0; r < 6; r++)
            if (t != f && f != r && t != r) (t, f, r),
    ];
    bool real((int, int, int) v) => canShow(faces, v.$1, v.$2, v.$3);
    bool opposite(int a, int b) =>
        faces[a].$1 == -faces[b].$1 &&
        faces[a].$2 == -faces[b].$2 &&
        faces[a].$3 == -faces[b].$3;
    bool hasOpposites((int, int, int) v) =>
        opposite(v.$1, v.$2) || opposite(v.$2, v.$3) || opposite(v.$1, v.$3);
    String cube((int, int, int) v) =>
        'c:${marks[v.$1]}.${marks[v.$2]}.${marks[v.$3]}';
    final answer = pick(views.where(real).toList());
    final impossible = views.where(hasOpposites).toList()..shuffle(random);
    final swapped = views.where((v) => !real(v) && !hasOpposites(v)).toList()
      ..shuffle(random);
    final wrong = [
      // At the top level some are only wrong because they are back to front.
      if (level > 3) ...swapped.take(2),
      ...impossible,
    ].take(3);
    final pairs = <String>{
      for (var a = 0; a < 6; a++)
        for (var b = a + 1; b < 6; b++)
          if (opposite(a, b))
            '${markNames[marks[a]]} and ${markNames[marks[b]]}',
    };
    return make(
      'netCube',
      'Which cube can this net make?',
      cube(answer),
      [for (final v in wrong) cube(v)],
      'Opposite sides can never be seen together: ${pairs.join(', ')}.',
      row: [
        'n:${[for (var i = 0; i < 6; i++) '${cells[i].$1}.${cells[i].$2}.${marks[i]}'].join(',')}',
      ],
      drawn: true,
    );
  }

  Question mirror() {
    final shape = oddShape(level < 3 ? 4 : 5, random);
    final flipped = mirrored(shape);
    return make(
      'mirror',
      'Which one is this shape in a mirror?',
      gridCode(flipped),
      [
        for (var q = 1; q < 4; q++) gridCode(turned(shape, q)),
        if (level > 2)
          for (var q = 1; q < 4; q++) gridCode(turned(flipped, q)),
      ],
      'A mirror swaps left and right, but keeps top and bottom.',
      row: [gridCode(shape)],
      drawn: true,
    );
  }
}

/// A worked example, shown before the first puzzle of each kind.
class Example {
  const Example(this.title, this.text, {this.row, this.answer});

  final String title;
  final String text;
  final List<String>? row;
  final String? answer;
}

final examples = {
  'shift': const Example(
    'Secret codes',
    'CAT is written as DBU. Look how each letter changed: C became D, A became '
        'B, T became U. Each moved 1 forward.\n\nSo DOG is written EPH. Find '
        'the rule first, then use it. The alphabet is there to help you count.',
  ),
  'sum': const Example(
    'Letters for numbers',
    'A = 2,  B = 3,  C = 5.\n\nWhat is A + B? Swap the letters for numbers: '
        '2 + 3 = 5. Then find the letter worth 5. The answer is C.',
  ),
  'letters': const Example(
    'Letter patterns',
    'AB   CD   EF   ?\n\nLook at the first letters: A, C, E. They jump 2, so '
        'next is G. The second letters B, D, F give H. The answer is GH.',
  ),
  'analogy': const Example(
    'Word links',
    '"Puppy" is to "dog" as "kitten" is to …\n\nA puppy is a young dog. A '
        'kitten is a young cat. The answer is "cat".',
  ),
  'oddWord': const Example(
    'Odd one out',
    'apple, banana, carrot, grape\n\nThree are fruits. A carrot is a '
        'vegetable, so it is the odd one out.',
  ),
  'next': Example(
    'Picture patterns',
    'Count the circles: one, two, three. The next picture has four. Look at '
        'shape, filling, number and direction.',
    row: [figure(0, 2, 1), figure(0, 2, 2), figure(0, 2, 3)],
    answer: figure(0, 2, 4),
  ),
  'oddPicture': Example(
    'Odd picture out',
    'Three of these are squares and one is a circle, so the circle is the odd '
        'one out. Other things, like filling, may differ: look for what only '
        'one picture has.',
    row: [figure(1, 0, 1), figure(1, 2, 1), figure(0, 0, 1), figure(1, 2, 2)],
    answer: figure(0, 0, 1),
  ),
  'turn': Example(
    'Turning shapes',
    'The answer is the same shape, spun round like a wheel. It is never '
        'flipped over.',
    row: const ['g:0.0,0.1,0.2,1.2'],
    answer: gridCode(turned(const [(0, 0), (0, 1), (0, 2), (1, 2)])),
  ),
  'fold': const Example(
    'Paper folding',
    'The dotted line shows where the paper folds, and the arrow shows which '
        'half moves. Holes go through every layer.\n\nOpened out, each hole '
        'has a partner the same distance the other side of the fold, like a '
        'mirror.',
    row: ['q:0.0.4.4:l:', 'q:2.0.2.4:-:2.1'],
    answer: 'p:1.1,2.1',
  ),
  'netFold': Example(
    'Cube nets',
    'A cube has 6 square sides. A net is those 6 squares laid flat. This cross '
        'folds up into a cube: the ends fold over to make the lid.\n\nFour in '
        'a block can never fold into a cube.',
    row: const [],
    answer: 'g:1.0,0.1,1.1,2.1,1.2,1.3',
  ),
  'netCube': Example(
    'Which cube?',
    'Imagine folding the net with the marks on the outside. Squares with one '
        'square between them in a straight line end up on opposite sides, so '
        'you can never see both at once.\n\nHere ring is opposite box, so no '
        'cube can show them both.',
    row: const ['n:1.0.4,0.1.0,1.1.1,2.1.2,1.2.3,1.3.5'],
    answer: 'c:4.1.2',
  ),
  'mirror': Example(
    'Mirror shapes',
    'Imagine a mirror standing beside the shape. Left and right swap over. Top '
        'stays at the top.',
    row: const ['g:0.0,0.1,0.2,1.2'],
    answer: gridCode(mirrored(const [(0, 0), (0, 1), (0, 2), (1, 2)])),
  ),
};
