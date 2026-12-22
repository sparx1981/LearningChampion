import 'dart:math';

import 'english.dart';
import 'questions.dart';
import 'reasoning.dart';

/// Everything that is practised.
enum Subject {
  maths('Maths'),
  english('English'),
  reasoning('Puzzles');

  const Subject(this.label);

  final String label;
}

enum Topic {
  tables('Times tables'),
  addSubtract('Add and take away'),
  multiplyDivide('Multiply and divide'),
  placeValue('Big numbers and rounding'),
  fractions('Fractions and decimals'),
  measures('Measuring'),
  time('Time'),
  money('Money'),
  shapes('Shapes and angles'),
  data('Tables and averages'),
  patterns('Number patterns'),
  spelling('Spelling', Subject.english),
  grammar('Grammar', Subject.english),
  words('Word meanings', Subject.english),
  reading('Reading', Subject.english),
  codes('Codes', Subject.reasoning),
  letters('Letter patterns', Subject.reasoning),
  wordPuzzles('Word puzzles', Subject.reasoning),
  pictures('Picture patterns', Subject.reasoning),
  turning('Turning shapes', Subject.reasoning),
  folding('Paper folding', Subject.reasoning),
  nets('Cube nets', Subject.reasoning);

  const Topic(this.label, [this.subject = Subject.maths]);

  final String label;
  final Subject subject;
}

/// Level 1 is Year 4 work. Level 4 is two-step, test-style work.
const maxLevel = 4;

// The players are real; every number in these stories is made up.
const _names = ['Saka', 'Kane', 'Bellingham', 'Foden', 'Russo', 'Toone'];
const _clubs = ['Rovers', 'United', 'City', 'Athletic', 'Town', 'Wanderers'];

/// A new question on [topic]. Times tables are built from facts instead, see
/// [trainingQuestion] and [matchQuestion].
Question questionFor(
  Topic topic,
  int level,
  Random random, [
  List<String> seen = const [],
]) {
  if (topic.subject == Subject.english) {
    return englishQuestion(topic, level, random, seen);
  }
  if (topic.subject == Subject.reasoning) {
    return reasoningQuestion(topic, level, random, seen);
  }
  final make = _Maker(topic, level.clamp(1, maxLevel), random);
  return switch (topic) {
    Topic.tables => matchQuestion(
      make.between(2, 12),
      make.between(2, 12),
      random,
    ),
    Topic.addSubtract => make.addSubtract(),
    Topic.multiplyDivide => make.multiplyDivide(),
    Topic.placeValue => make.placeValue(),
    Topic.fractions => make.fractions(),
    Topic.measures => make.measures(),
    Topic.time => make.time(),
    Topic.money => make.money(),
    Topic.shapes => make.shapes(),
    Topic.data => make.data(),
    Topic.patterns => make.patterns(),
    _ => throw ArgumentError('$topic'),
  };
}

/// 45p, £3 or £3.05.
String pounds(int pence) {
  if (pence < 100) return '${pence}p';
  if (pence % 100 == 0) return '£${pence ~/ 100}';
  return '£${pence ~/ 100}.${(pence % 100).toString().padLeft(2, '0')}';
}

/// A time on a 12 hour clock, given as minutes after 12:00.
String clockTime(int minutes) {
  final m = minutes % 720;
  final hour = m ~/ 60 == 0 ? 12 : m ~/ 60;
  return '$hour:${(m % 60).toString().padLeft(2, '0')}';
}

/// 1,234 with its comma.
String grouped(int n) => n.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

class _Maker {
  _Maker(this.topic, this.level, this.random);

  final Topic topic;
  final int level;
  final Random random;

  int between(int low, int high) => low + random.nextInt(high - low + 1);
  T pick<T>(List<T> from) => from[random.nextInt(from.length)];
  String get name => pick(_names);

  /// Answered on the number pad.
  Question number(String prompt, int answer, String explanation) => Question(
    topic: topic,
    prompt: prompt,
    answer: '$answer',
    explanation: explanation,
  );

  /// Answered by tapping one of up to four choices.
  Question choice(
    String prompt,
    String answer,
    List<String> wrong,
    String explanation,
  ) {
    final others = (wrong.toSet()..remove(answer)).toList()..shuffle(random);
    return Question(
      topic: topic,
      prompt: prompt,
      answer: answer,
      explanation: explanation,
      choices: [answer, ...others.take(3)]..shuffle(random),
    );
  }

  Question addSubtract() {
    final (low, high) = switch (level) {
      1 => (15, 99),
      2 => (120, 999),
      3 => (1200, 9999),
      _ => (1500, 9000),
    };
    final a = between(low, high), b = between(low, high);
    final big = max(a, b), small = min(a, b);
    if (level == 4) {
      final c = between(200, small);
      return number(
        'A stadium holds ${grouped(big + small)} fans. ${grouped(big)} home '
            'fans and ${grouped(c)} away fans are inside. How many seats are '
            'empty?',
        small - c,
        '${grouped(big)} + ${grouped(c)} = ${grouped(big + c)}, then '
            '${grouped(big + small)} − ${grouped(big + c)} = '
            '${grouped(small - c)}.',
      );
    }
    return switch (random.nextInt(4)) {
      0 => number(
        '${grouped(a)} + ${grouped(b)} = ?',
        a + b,
        '${grouped(a)} + ${grouped(b)} = ${grouped(a + b)}.',
      ),
      1 => number(
        '${grouped(big)} − ${grouped(small)} = ?',
        big - small,
        '${grouped(big)} − ${grouped(small)} = ${grouped(big - small)}.',
      ),
      2 => number(
        '${grouped(a)} fans are in the ground and ${grouped(b)} more arrive. How many fans are '
            'there now?',
        a + b,
        '${grouped(a)} + ${grouped(b)} = ${grouped(a + b)}.',
      ),
      _ => number(
        '$name\'s fan club had ${grouped(big)} badges and gave away ${grouped(small)}. How many are '
            'left?',
        big - small,
        '${grouped(big)} − ${grouped(small)} = ${grouped(big - small)}.',
      ),
    };
  }

  Question multiplyDivide() {
    final by = between(3, level < 3 ? 6 : 9);
    switch (level) {
      case 1:
        final a = between(12, 40);
        return random.nextBool()
            ? number(
                '$a × $by = ?',
                a * by,
                '${a ~/ 10 * 10} × $by = ${a ~/ 10 * 10 * by} and '
                    '${a % 10} × $by = ${a % 10 * by}. Together: ${a * by}.',
              )
            : number(
                '${a * by} players are split into teams of $by. How many teams '
                    'are there?',
                a,
                '${a * by} ÷ $by = $a, because $a × $by = ${a * by}.',
              );
      case 2:
        if (random.nextBool()) {
          final a = between(3, 95), ten = pick([10, 100]);
          return number(
            '$a × $ten = ?',
            a * ten,
            'Multiplying by $ten moves each digit ${ten == 10 ? 'one place' : 'two places'} to the left.',
          );
        }
        final a = between(112, 320);
        return number(
          'The team bus drives $a km on each of $by away days. How far is '
              'that altogether, in km?',
          a * by,
          '$a × $by = ${a * by}.',
        );
      case 3:
        if (random.nextBool()) {
          final a = between(13, 48), b = between(12, 29);
          return number(
            'A shop sells $a shirts a day. How many shirts is that in $b days?',
            a * b,
            '$a × ${b ~/ 10 * 10} = ${a * (b ~/ 10 * 10)} and $a × ${b % 10} = '
                '${a * (b % 10)}. Together: ${a * b}.',
          );
        }
        final each = between(14, 60), spare = between(1, by - 1);
        return number(
          '${each * by + spare} stickers are shared equally between $by '
              'friends. How many stickers are left over?',
          spare,
          'Each friend gets $each, which uses ${each * by}. That leaves $spare.',
        );
      default:
        final seats = pick([24, 36, 45, 52]);
        var fans = between(150, 600);
        if (fans % seats == 0) fans++;
        final coaches = fans ~/ seats + 1;
        return number(
          '$fans fans travel by coach. Each coach holds $seats. What is the '
              'smallest number of coaches needed?',
          coaches,
          '$fans ÷ $seats is ${fans ~/ seats} remainder ${fans % seats}, so '
              'one more coach is needed for the rest: $coaches.',
        );
    }
  }

  Question placeValue() {
    switch (level) {
      case 1:
        final n = between(1234, 9876);
        if (random.nextBool()) {
          final to = pick([10, 100, 1000]);
          return number(
            'Round ${grouped(n)} to the nearest ${grouped(to)}.',
            (n + to ~/ 2) ~/ to * to,
            'Look at the digit to the right of the ${grouped(to)}s: 5 or more '
                'rounds up.',
          );
        }
        final more = pick([10, 100, 1000]);
        final up = random.nextBool();
        final answer = up ? n + more : n - more;
        return number(
          'What is ${grouped(more)} ${up ? 'more' : 'less'} than ${grouped(n)}?',
          answer,
          'Count ${up ? 'on' : 'back'} ${grouped(more)} from ${grouped(n)} to get '
              '${grouped(answer)}.',
        );
      case 2:
        final digits = ([
          1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
        ]..shuffle(random)).take(4).toList();
        final n = int.parse(digits.join());
        final at = random.nextInt(3);
        final value = digits[at] * [1000, 100, 10][at];
        return choice(
          'In ${grouped(n)}, what is the digit ${digits[at]} worth?',
          grouped(value),
          [
            for (final k in [1, 10, 100, 1000]) grouped(digits[at] * k),
          ],
          'It is in the ${['thousands', 'hundreds', 'tens'][at]} place.',
        );
      case 3:
        final start = between(1, 9), drop = between(start + 1, start + 9);
        return choice(
          'At a winter match it is $start°C. It gets $drop degrees colder. '
              'What is the temperature now?',
          '${start - drop}°C',
          [
            '${drop - start}°C',
            '${start - drop - 1}°C',
            '${start - drop + 1}°C',
            '${-start - drop}°C',
          ],
          'Count down $start to reach 0°C, then ${drop - start} more.',
        );
      default:
        final n = between(23456, 89999);
        final to = pick([1000, 10000]);
        return number(
          'A crowd of ${grouped(n)} watched the final. Round it to the nearest '
              '${grouped(to)}.',
          (n + to ~/ 2) ~/ to * to,
          'Look at the digit to the right of the ${grouped(to)}s: 5 or more '
              'rounds up.',
        );
    }
  }

  Question fractions() {
    switch (level) {
      case 1:
        final bottom = pick([2, 3, 4, 5, 10]);
        final top = between(1, bottom - 1), share = between(2, 9);
        final total = bottom * share;
        return number(
          'What is $top/$bottom of $total?',
          top * share,
          top == 1
              ? '$total shared into $bottom equal parts is $share each.'
              : '1/$bottom of $total is $share, so $top/$bottom is '
                    '${top * share}.',
        );
      case 2:
        final (top, bottom) = pick([
          (1, 2),
          (1, 3),
          (1, 4),
          (3, 4),
          (2, 3),
          (2, 5),
          (3, 5),
        ]);
        final k = between(2, 4);
        return choice(
          'Which fraction is equal to $top/$bottom?',
          '${top * k}/${bottom * k}',
          // Each of these has a different value from top/bottom.
          [
            '${top * k + 1}/${bottom * k}',
            '${top * k}/${bottom * k + 1}',
            '${top + k}/${bottom + k}',
            '${top * k}/${bottom * k + 2}',
          ],
          'Multiply the top and bottom of $top/$bottom by $k.',
        );
      case 3:
        if (random.nextBool()) {
          final (fraction, decimal) = pick([
            ('1/2', '0.5'),
            ('1/4', '0.25'),
            ('3/4', '0.75'),
            ('1/10', '0.1'),
            ('3/10', '0.3'),
            ('7/10', '0.7'),
            ('1/5', '0.2'),
            ('2/5', '0.4'),
            ('1/100', '0.01'),
          ]);
          return choice('Which decimal is the same as $fraction?', decimal, [
            '0.5',
            '0.25',
            '0.75',
            '0.1',
            '0.3',
            '0.7',
            '0.2',
            '0.4',
            '0.01',
            '0.04',
          ], '$fraction = $decimal.');
        }
        final bottom = between(5, 12);
        final a = between(1, bottom - 2), b = between(1, bottom - 1 - a);
        return choice(
          '$a/$bottom + $b/$bottom = ?',
          '${a + b}/$bottom',
          [
            '${a + b}/${bottom * 2}',
            '${a + b + 1}/$bottom',
            '${a * b}/${bottom + 1}',
            '${a + b}/${bottom + 1}',
          ],
          'The bottom number stays the same: add the tops, $a + $b = ${a + b}.',
        );
      default:
        final (percent, part) = pick([(50, 2), (25, 4), (10, 10), (20, 5)]);
        final share = between(3, 30), total = part * share;
        return number(
          '$name took $total shots in training and scored $percent% of them. '
              'How many shots were NOT scored?',
          total - share,
          '$percent% of $total is $share, and $total − $share = ${total - share}.',
        );
    }
  }

  Question measures() {
    switch (level) {
      case 1:
        final (big, small, per) = pick([
          ('metres', 'centimetres', 100),
          ('kilometres', 'metres', 1000),
          ('kilograms', 'grams', 1000),
          ('litres', 'millilitres', 1000),
        ]);
        final n = between(2, 9);
        return number(
          'How many $small are there in $n $big?',
          n * per,
          '1 ${big.substring(0, big.length - 1)} is ${grouped(per)} $small, so '
              '$n is ${grouped(n * per)}.',
        );
      case 2:
        final long = between(20, 60), wide = between(10, long - 5);
        return number(
          'A training pitch is $long m long and $wide m wide. How far is it '
              'all the way round, in metres?',
          2 * (long + wide),
          '$long + $wide + $long + $wide = ${2 * (long + wide)}.',
        );
      case 3:
        final long = between(8, 25), wide = between(3, 9);
        return number(
          'A goal area is $long m long and $wide m wide. What is its area in '
              'square metres?',
          long * wide,
          'Area is length × width: $long × $wide = ${long * wide}.',
        );
      default:
        final bottles = between(6, 12), size = pick([250, 500, 750]);
        final litres = (bottles * size + 999) ~/ 1000 + between(1, 3);
        final left = litres * 1000 - bottles * size;
        return number(
          'A tank holds $litres litres. It is used to fill $bottles bottles of '
              '$size ml each. '
              'How many millilitres are left in the tank?',
          left,
          '$bottles × $size = ${grouped(bottles * size)} ml, and '
              '${grouped(litres * 1000)} − ${grouped(bottles * size)} = '
              '${grouped(left)} ml.',
        );
    }
  }

  Question time() {
    final start = between(1, 10) * 60 + between(0, 11) * 5;
    List<String> near(int m) => [
      for (final d in [-60, -10, -5, 5, 10, 40, 60]) clockTime(m + d),
    ];
    switch (level) {
      case 1:
        final add = between(2, 11) * 5;
        return choice(
          'Training starts at ${clockTime(start)} and lasts $add minutes. When '
              'does it finish?',
          clockTime(start + add),
          near(start + add),
          'Count on $add minutes from ${clockTime(start)}.',
        );
      case 2:
        final length = between(5, 19) * 5 + between(1, 4);
        return number(
          'A match starts at ${clockTime(start)} and ends at '
              '${clockTime(start + length)}. How many minutes is that?',
          length,
          'Count on from ${clockTime(start)} to ${clockTime(start + length)}.',
        );
      case 3:
        final late = between(5, 11) * 60 + between(1, 11) * 5;
        final hour = late ~/ 60 + 12;
        final shown = '$hour:${(late % 60).toString().padLeft(2, '0')}';
        return choice(
          'The big screen says kick-off is at $shown. What time is that on a '
              '12 hour clock?',
          '${clockTime(late)} pm',
          [
            '${clockTime(late)} am',
            '${clockTime(late + 120)} pm',
            '${clockTime(late - 120)} pm',
            '${clockTime(late + 60)} pm',
          ],
          'Take 12 hours away from $shown, and it is after midday.',
        );
      default:
        final warm = between(3, 6) * 5, half = 45, rest = 15;
        final total = warm + half * 2 + rest;
        return choice(
          'The warm-up starts at ${clockTime(start)} and lasts $warm minutes. '
              'Then come two halves of $half minutes with a $rest minute break. '
              'When is the final whistle?',
          clockTime(start + total),
          near(start + total),
          '$warm + 45 + 15 + 45 = $total minutes after ${clockTime(start)}.',
        );
    }
  }

  Question money() {
    List<String> near(int p) => [
      for (final d in [-100, -20, -10, -5, 5, 10, 20, 100])
        if (p + d > 0) pounds(p + d),
    ];
    switch (level) {
      case 1:
        final price = between(3, 19) * 5;
        return choice(
          'A football sticker pack costs ${pounds(price)}. How much change do '
              'you get from £1?',
          pounds(100 - price),
          // Change from £1 is always less than £1.
          [
            for (var p = 5; p < 100; p += 5)
              if ((p - 100 + price).abs() <= 25) pounds(p),
          ],
          '100p − ${price}p = ${100 - price}p.',
        );
      case 2:
        final drink = between(16, 29) * 5, pie = between(40, 70) * 5;
        return choice(
          'At the ground a drink costs ${pounds(drink)} and a pie costs '
              '${pounds(pie)}. What do they cost together?',
          pounds(drink + pie),
          near(drink + pie),
          '${pounds(drink)} + ${pounds(pie)} = ${pounds(drink + pie)}.',
        );
      case 3:
        final each = between(5, 19) * 25, count = between(3, 8);
        return choice(
          'A programme costs ${pounds(each)}. How much do $count programmes '
              'cost?',
          pounds(each * count),
          [
            ...near(each * count),
            pounds(each * (count - 1)),
            pounds(each * (count + 1)),
          ],
          '$count × ${pounds(each)} = ${pounds(each * count)}.',
        );
      default:
        final adult = between(12, 24), child = between(5, 11);
        final adults = between(1, 2), children = between(2, 3);
        final cost = adults * adult + children * child;
        final paid = (cost ~/ 20 + 1) * 20;
        return number(
          'Tickets cost £$adult for an adult and £$child for a child. A family '
              'buys $adults adult and $children child tickets and pays £$paid. '
              'How many pounds change do they get?',
          paid - cost,
          'The tickets cost £$cost, and £$paid − £$cost = £${paid - cost}.',
        );
    }
  }

  Question shapes() {
    switch (level) {
      case 1:
        final (shape, sides) = pick([
          ('quadrilateral', 4),
          ('pentagon', 5),
          ('hexagon', 6),
          ('heptagon', 7),
          ('octagon', 8),
        ]);
        return number(
          'How many sides does a $shape have?',
          sides,
          'A $shape has $sides sides.',
        );
      case 2:
        final angle = between(2, 34) * 5;
        final kind = angle < 90
            ? 'Acute'
            : (angle == 90 ? 'Right angle' : 'Obtuse');
        return choice(
          'A pass turns through $angle°. What kind of angle is that?',
          kind,
          ['Acute', 'Right angle', 'Obtuse', 'Reflex'],
          'Acute is less than 90°, a right angle is 90°, obtuse is between 90° '
              'and 180°.',
        );
      case 3:
        final a = between(25, 155);
        return number(
          'Two angles sit together on a straight line. One is $a°. How many '
              'degrees is the other?',
          180 - a,
          'Angles on a straight line add up to 180°.',
        );
      default:
        final a = between(30, 80), b = between(30, 80);
        return number(
          'Two angles in a triangle are $a° and $b°. How many degrees is the '
              'third?',
          180 - a - b,
          'The angles in a triangle add up to 180°: 180 − $a − $b = ${180 - a - b}.',
        );
    }
  }

  Question data() {
    final clubs = ([
      ..._clubs,
    ]..shuffle(random)).take(level < 3 ? 3 : 4).toList();
    // Different totals, so there is always one clear answer.
    final points = ([
      for (var p = 3; p <= 30; p++) p,
    ]..shuffle(random)).take(clubs.length).toList();
    final table = [
      for (var i = 0; i < clubs.length; i++) '${clubs[i]}: ${points[i]}',
    ].join('\n');
    final best = points.indexOf(points.reduce(max));
    final worst = points.indexOf(points.reduce(min));
    switch (level) {
      case 1:
        return choice(
          'League points\n$table\n\nWho is top of the table?',
          clubs[best],
          clubs,
          '${clubs[best]} have the most points: ${points[best]}.',
        );
      case 2:
        final gap = points[best] - points[worst];
        return number(
          'League points\n$table\n\nHow many more points do ${clubs[best]} have '
              'than ${clubs[worst]}?',
          gap,
          '${points[best]} − ${points[worst]} = $gap.',
        );
      case 3:
        final total = points.reduce((a, b) => a + b);
        return number(
          'Goals scored\n$table\n\nHow many goals were scored altogether?',
          total,
          '${points.join(' + ')} = $total.',
        );
      default:
        // Four scores that share out evenly.
        final mean = between(4, 9), up = between(1, 3), over = between(1, 3);
        final goals = [mean + up, mean - up, mean - over, mean + over]
          ..shuffle(random);
        return number(
          '$name\'s team scored ${goals.join(', ')} goals in four games. What '
              'is the mean (average) number of goals?',
          mean,
          'Add them to get ${mean * 4}, then divide by 4 to get $mean.',
        );
    }
  }

  Question patterns() {
    switch (level) {
      case 1:
      case 2:
        final step = level == 1
            ? pick([2, 3, 4, 5, 10])
            : pick([6, 7, 9, 25, 50]);
        final start = between(1, 30);
        final down = level == 2 && random.nextBool();
        final terms = [
          for (var i = 0; i < 5; i++)
            down ? start + step * (5 - i) : start + step * i,
        ];
        return number(
          'What comes next?\n${terms.take(4).join(', ')}, …',
          terms.last,
          'The numbers go ${down ? 'down' : 'up'} by $step each time.',
        );
      case 3:
        // The gap grows by one each time.
        final terms = [between(1, 9)];
        var gap = between(1, 4);
        for (var i = 0; i < 4; i++) {
          terms.add(terms.last + gap++);
        }
        return number(
          'What comes next?\n${terms.take(4).join(', ')}, …',
          terms.last,
          'The gap grows by 1 each time: the last gap is ${terms[4] - terms[3]}.',
        );
      default:
        final times = between(2, 6),
            add = between(1, 9),
            input = between(4, 12);
        return number(
          'A number machine multiplies by $times, then adds $add. The answer '
              'that comes out is ${input * times + add}. What number went in?',
          input,
          'Work backwards: take away $add, then divide by $times.',
        );
    }
  }
}
