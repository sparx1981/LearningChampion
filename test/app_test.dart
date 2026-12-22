import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_champion/badges.dart';
import 'package:learning_champion/english.dart';
import 'package:learning_champion/english_words.dart';
import 'package:learning_champion/passages.dart';
import 'package:learning_champion/puzzle_words.dart';
import 'package:learning_champion/reasoning.dart';
import 'package:learning_champion/screens/squad.dart';
import 'package:learning_champion/league.dart';
import 'package:learning_champion/main.dart';
import 'package:learning_champion/maths.dart';
import 'package:learning_champion/players.dart';
import 'package:learning_champion/questions.dart';
import 'package:learning_champion/screens/market.dart';
import 'package:learning_champion/screens/parent.dart';
import 'package:learning_champion/screens/round.dart';
import 'package:learning_champion/screens/trophies.dart';
import 'package:learning_champion/sfx.dart';
import 'package:learning_champion/spatial.dart';
import 'package:learning_champion/shot.dart';
import 'package:learning_champion/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Store> freshStore() async {
  SharedPreferences.setMockInitialValues({});
  return Store.load();
}

Future<void> tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pump();
}

/// Gives the right answer, or a wrong one, to [question].
Future<void> answer(
  WidgetTester tester,
  Question question, {
  required bool right,
}) async {
  final choices = question.choices;
  if (choices != null) {
    final pick = choices.firstWhere((c) => (c == question.answer) == right);
    final button = find.byKey(Key('choice-$pick'));
    await tester.ensureVisible(button);
    await tester.tap(button);
  } else {
    final wrong = question.answer == '1' ? '2' : '1';
    for (final digit in (right ? question.answer : wrong).split('')) {
      await tap(tester, digit);
    }
    await tester.ensureVisible(find.byIcon(Icons.check));
    await tester.tap(find.byIcon(Icons.check));
  }
}

/// Closes a worked example, if one is showing.
Future<void> readExample(WidgetTester tester) async {
  if (find.text('I get it').evaluate().isEmpty) return;
  await tap(tester, 'I get it');
  // Settling would run the question clock out, so just step on.
  await tester.pump();
}

/// Plays a whole round, answering every question right or wrong.
Future<void> playRound(WidgetTester tester, {required bool right}) async {
  await tap(tester, 'Kick off');
  final state = tester.state<RoundScreenState>(find.byType(RoundScreen));
  for (final question in state.questions) {
    await readExample(tester);
    await answer(tester, question, right: right);
    // Let any full-screen replay finish.
    await tester.pumpAndSettle();
    await tap(tester, 'Next');
  }
  await tester.pumpAndSettle();
}

void main() {
  test('every answer matches its sum', () {
    final random = Random(1);
    for (var i = 0; i < 2000; i++) {
      final a = 2 + random.nextInt(11), b = 2 + random.nextInt(11);
      expect(trainingQuestion(a, b).answer, '${a * b}');
      final q = matchQuestion(a, b, random);
      expect(q.answer, '${q.prompt.contains('shares') ? b : a * b}');
    }
  });

  test('facts are different, suit the age, and favour missed ones', () {
    for (final age in ageGroups) {
      final facts = pickFacts(age, 10, {}, Random(age));
      expect(facts.map((f) => factKeyFor(f.$1, f.$2)).toSet(), hasLength(10));
      for (final (a, b) in facts) {
        expect(
          tablesForAge(age).contains(a) || tablesForAge(age).contains(b),
          isTrue,
        );
      }
    }
    var seen = 0;
    for (var seed = 0; seed < 200; seed++) {
      final facts = pickFacts(9, 10, {'7x8': 6}, Random(seed));
      if (facts.any((f) => factKeyFor(f.$1, f.$2) == '7x8')) seen++;
    }
    // Unweighted, a given fact would appear in about 30 of 200 rounds.
    expect(seen, greaterThan(100));
  });

  testWidgets('new player signs up, trains and wins a match', (tester) async {
    final store = await freshStore();
    await tester.pumpWidget(LearningChampionApp(store: store));

    await tester.enterText(find.byType(TextField), 'Sam');
    await tap(tester, '9');
    await tap(tester, 'Next');
    await tester.pumpAndSettle();
    await tap(tester, 'Save my club');
    await tester.pumpAndSettle();
    expect(find.text('Hi Sam!'), findsOneWidget);
    // The coach explains the menu the first time.
    expect(find.text('Coins'), findsOneWidget);
    await tap(tester, 'Next');
    await tester.pumpAndSettle();
    expect(find.text('Weekly goal'), findsOneWidget);
    await tap(tester, 'Skip');
    await tester.pumpAndSettle();
    expect(store.toured, isTrue);

    await tap(tester, 'Training');
    await tester.pumpAndSettle();
    await tap(tester, 'Mixed practice');
    await tester.pumpAndSettle();
    await playRound(tester, right: true);
    expect(find.text('You got 10 out of 10'), findsOneWidget);
    expect(find.text('New badge: Ten out of ten!'), findsOneWidget);
    // 10 right answers, and 5 for playing today.
    expect(store.coins, 15);
    await tap(tester, 'Back to the club');
    await tester.pumpAndSettle();

    await tap(tester, 'Match day');
    await tester.pumpAndSettle();
    await playRound(tester, right: true);
    expect(find.text('You won: 5 - 0'), findsOneWidget);
    expect(store.coins, 35);
    expect(store.wins, 1);
    expect(store.season.round, 1);
    expect(store.season.rows.first.points, 3);
  });

  testWidgets('wrong answers are explained and remembered', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(store: store, kind: RoundKind.match),
      ),
    );
    await playRound(tester, right: false);
    expect(find.text('You lost: 0 - 5'), findsOneWidget);
    expect(store.coins, 0);
    // Two times table facts are remembered; the other topics drop no lower.
    expect(store.weights, hasLength(2));
  });

  testWidgets('running out of time counts as a miss', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(store: store, kind: RoundKind.speed),
      ),
    );
    await tap(tester, 'Kick off');
    await tester.pump(const Duration(seconds: 7));
    await tester.pump();
    expect(find.text('Not this time.'), findsOneWidget);
  });

  test('every question has one sensible answer', () {
    final random = Random(7);
    for (final topic in Topic.values) {
      for (var level = 1; level <= maxLevel; level++) {
        for (var i = 0; i < 500; i++) {
          final q = questionFor(topic, level, random);
          final why = '$topic $level: ${q.prompt} -> ${q.answer} ${q.choices}';
          expect(q.explanation, isNotEmpty, reason: why);
          final choices = q.choices;
          if (choices == null) {
            expect(
              int.parse(q.answer),
              inInclusiveRange(0, 99999),
              reason: why,
            );
          } else {
            expect(choices, contains(q.answer), reason: why);
            expect(choices.toSet(), hasLength(choices.length), reason: why);
            expect(choices.length, inInclusiveRange(3, 4), reason: why);
            // No wrong choice may be worth the same as the right fraction.
            double? value(String s) {
              final parts = s.split('/');
              return parts.length == 2
                  ? int.parse(parts[0]) / int.parse(parts[1])
                  : null;
            }

            if (value(q.answer) != null) {
              expect(
                choices.where((c) => value(c) == value(q.answer)),
                hasLength(1),
                reason: why,
              );
            }
          }
        }
      }
    }
  });

  test('sums, money and clocks are written correctly', () {
    final random = Random(3);
    for (var i = 0; i < 500; i++) {
      final q = questionFor(Topic.addSubtract, 1 + i % 3, random);
      final sum = RegExp(r'^([\d,]+) ([+−]) ([\d,]+) = \?$')
          .firstMatch(q.prompt);
      if (sum == null) continue;
      int read(String s) => int.parse(s.replaceAll(',', ''));
      final a = read(sum[1]!), b = read(sum[3]!);
      expect(q.answer, '${sum[2] == '+' ? a + b : a - b}');
    }
    expect([pounds(45), pounds(300), pounds(305)], ['45p', '£3', '£3.05']);
    expect(
      [clockTime(0), clockTime(65), clockTime(725)],
      ['12:00', '1:05', '12:05'],
    );
    expect(grouped(1234567), '1,234,567');
  });

  test('English banks have no repeats and stories have four choices', () {
    for (final bank in spellings) {
      for (final entry in bank) {
        expect(entry.split(' ').toSet(), hasLength(4), reason: entry);
      }
      final right = [for (final entry in bank) entry.split(' ').first];
      expect(right.toSet(), hasLength(right.length));
      expect(bank.length, greaterThanOrEqualTo(75));
    }
    for (final level in grammar) {
      for (final (prompt, choices, _) in level) {
        final all = choices.split('|');
        expect(all.toSet(), hasLength(all.length), reason: prompt);
      }
      expect(level.map(grammarId).toSet(), hasLength(level.length));
    }
    for (final level in wordMeanings) {
      for (final (word, _, choices) in level) {
        expect(choices.split(' ').toSet(), hasLength(4), reason: word);
      }
      expect(level.map(wordId).toSet(), hasLength(level.length));
    }
    final titles = [
      for (final level in passages)
        for (final story in level) story.title,
    ];
    expect(titles.toSet(), hasLength(titles.length));
    for (final level in passages) {
      expect(level.length, greaterThanOrEqualTo(15));
      for (final story in level) {
        expect(story.questions, hasLength(4), reason: story.title);
        for (final (prompt, choices, _) in story.questions) {
          expect(choices.split('|').toSet(), hasLength(4), reason: prompt);
        }
      }
    }
  });

  test('turned and flipped shapes are never confused', () {
    final random = Random(9);
    for (var i = 0; i < 100; i++) {
      final shape = oddShape(4 + i % 3, random);
      final turns = {for (var q = 0; q < 4; q++) gridCode(turned(shape, q))};
      final flips = {
        for (var q = 0; q < 4; q++) gridCode(turned(mirrored(shape), q)),
      };
      expect(turns, hasLength(4));
      expect(turns.intersection(flips), isEmpty);
    }
  });

  test('only one picture can be the odd one out', () {
    final random = Random(4);
    for (var i = 0; i < 2000; i++) {
      final q = questionFor(Topic.pictures, 1 + i % 4, random);
      if (q.kind != 'oddPicture') continue;
      // For each feature, is there a picture that alone differs from the rest?
      final features = [for (final c in q.choices!) c.split(':').sublist(1)];
      final loners = <int>{};
      for (var f = 0; f < 4; f++) {
        for (var p = 0; p < 4; p++) {
          final others = [
            for (var o = 0; o < 4; o++)
              if (o != p) features[o][f],
          ];
          if (others.toSet().length == 1 && others.first != features[p][f]) {
            loners.add(p);
          }
        }
      }
      expect(loners, {q.choices!.indexOf(q.answer)}, reason: '${q.choices}');
    }
  });

  test('codes and word puzzles are sound', () {
    expect(shiftWord('CAT', [1]), 'DBU');
    expect(shiftWord('ZOO', [1, -1]), 'ANP');
    for (final level in analogies) {
      expect(level.length, greaterThanOrEqualTo(40));
      expect({for (final (words, _) in level) words}, hasLength(level.length));
      for (final (words, choices) in level) {
        expect(words.split(' '), hasLength(3), reason: words);
        expect(choices.split(' ').toSet(), hasLength(4), reason: choices);
      }
    }
    for (final level in oddWords) {
      expect(level.length, greaterThanOrEqualTo(40));
      expect({
        for (final (words, _) in level) (words.split(' ')..sort()).join(),
      }, hasLength(level.length));
      for (final (words, _) in level) {
        expect(words.split(' ').toSet(), hasLength(4), reason: words);
      }
    }
  });

  testWidgets('a new puzzle is explained once', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    Future<void> start() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          home: RoundScreen(
            store: store,
            kind: RoundKind.training,
            topic: Topic.letters,
          ),
        ),
      );
      await tap(tester, 'Kick off');
    }

    await start();
    expect(find.text('How it works: Letter patterns'), findsOneWidget);
    await readExample(tester);
    expect(find.text('How it works: Letter patterns'), findsNothing);
    await start();
    expect(find.text('How it works: Letter patterns'), findsNothing);
    await tap(tester, 'Show me how');
    expect(find.text('How it works: Letter patterns'), findsOneWidget);
  });

  testWidgets('picture puzzles can be played through', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    for (final topic in [
      Topic.pictures,
      Topic.turning,
      Topic.folding,
      Topic.nets,
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          home: RoundScreen(
            store: store,
            kind: RoundKind.training,
            topic: topic,
          ),
        ),
      );
      await playRound(tester, right: true);
      expect(find.text('You got 10 out of 10'), findsOneWidget);
    }
  });

  test('the cup is won once a week, with more for a new best', () async {
    final store = await freshStore();
    final monday = DateTime(2026, 12, 21);
    expect((await store.recordMock(cupPassMark - 1, monday)).wonCup, isFalse);
    final first = await store.recordMock(20, monday);
    expect((first.wonCup, first.coins), (true, cupCoins + bestCoins));
    expect((await store.recordMock(25, monday)).coins, 0);
    final next = await store.recordMock(20, DateTime(2026, 12, 28));
    expect((next.coins, next.newBest), (cupCoins, false));
    expect((store.cups, store.bestMock), (2, 25));
  });

  testWidgets('a mock test is marked at the end', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(store: store, kind: RoundKind.mock),
      ),
    );
    await tap(tester, 'Kick off');
    final state = tester.state<RoundScreenState>(find.byType(RoundScreen));
    expect(state.questions, hasLength(30));
    for (final (i, question) in state.questions.indexed) {
      await readExample(tester);
      if (i == 0) {
        await tap(tester, 'Skip this one');
        continue;
      }
      await answer(tester, question, right: true);
      // The clock is running, so settling would use it all up.
      await tester.pump();
      expect(find.text('Correct!'), findsNothing);
    }
    await tester.pumpAndSettle();
    expect(find.text('You got 29 out of 30'), findsOneWidget);
    expect(find.text('You won the cup! +$cupCoins coins'), findsOneWidget);
    await tap(tester, 'Check my mistakes');
    await tester.pumpAndSettle();
    expect(find.text('You skipped this one.'), findsOneWidget);
  });

  testWidgets('a mock test ends when time runs out', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(store: store, kind: RoundKind.mock),
      ),
    );
    await tap(tester, 'Kick off');
    await tester.pump(mockLength + const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('You got 0 out of 30'), findsOneWidget);
    expect(store.cups, 0);
  });

  testWidgets('the parent area is locked and shows progress', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await store.recordMock(21, DateTime(2026, 12, 22), {
      'maths': 8,
      'english': 7,
      'reasoning': 6,
    });
    for (var i = 0; i < 6; i++) {
      await store.recordResult(Topic.fractions, i.isEven && i < 3);
      await store.recordResult(Topic.money, true);
    }
    await store.recordAnswer(factKeyFor(7, 8), false);
    await store.addMistake(
      const Mistake(
        topic: Topic.fractions,
        prompt: 'What is 1/2 of 10?',
        given: '4',
        answer: '5',
      ),
    );
    expect(store.topicScores.first.topic, Topic.fractions);
    expect(store.topicScores.first.weak, isTrue);

    Future<void> open() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(MaterialApp(home: ParentGate(store: store)));
    }

    Future<void> enter(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tap(tester, 'OK');
      await tester.pumpAndSettle();
    }

    await open();
    await enter('1234');
    await enter('9999');
    expect(store.pin, isNull);
    await enter('1234');
    await enter('1234');
    expect(store.pin, '1234');
    expect(find.text('21 out of 30'), findsOneWidget);
    expect(find.text('7 × 8'), findsOneWidget);
    expect(find.text('What is 1/2 of 10?'), findsOneWidget);
    expect(find.text('Needs work: 2 of the last 6 right'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('focus-fractions')));
    await tester.tap(find.byKey(const Key('focus-fractions')));
    await tester.pump();
    expect(store.focus, Topic.fractions);

    await open();
    await enter('0000');
    expect(find.text('21 out of 30'), findsNothing);
    await enter('1234');
    expect(find.text('21 out of 30'), findsOneWidget);
  });

  testWidgets('the focus topic turns up more often', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    for (final topic in [Topic.fractions, Topic.tables, Topic.turning]) {
      await store.setFocus(topic);
      for (var seed = 0; seed < 5; seed++) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          MaterialApp(
            home: RoundScreen(
              store: store,
              kind: RoundKind.match,
              random: Random(seed),
            ),
          ),
        );
        final state = tester.state<RoundScreenState>(find.byType(RoundScreen));
        expect(
          state.questions.where((q) => q.topic == topic).length,
          greaterThanOrEqualTo(focusQuestions),
        );
        expect(state.questions, hasLength(questionsPerRound));
      }
    }
  });

  test('folded paper opens out like a mirror', () {
    expect(unfolded('l', [(2, 1)]), {(2, 1), (1, 1)});
    expect(unfolded('r', [(0, 0)]), {(0, 0), (3, 0)});
    expect(unfolded('lt', [(2, 3)]), {(2, 3), (1, 3), (2, 0), (1, 0)});
    expect(unfolded('ll', [(3, 0)]), {(3, 0), (2, 0), (1, 0), (0, 0)});
    final random = Random(2);
    for (var i = 0; i < 800; i++) {
      final q = questionFor(Topic.folding, 1 + i % 4, random);
      final [folds, holes] = q.unfold!.split(':');
      expect(q.answer, 'p:${holeText(unfolded(folds, holesFrom(holes)))}');
      expect(q.choices!.toSet(), hasLength(4));
      // Holes are only punched where there is paper.
      final paper = foldSteps(folds).last;
      for (final (x, y) in holesFrom(holes)) {
        expect(x >= paper.x && x < paper.x + paper.w, isTrue);
        expect(y >= paper.y && y < paper.y + paper.h, isTrue);
      }
    }
  });

  test('exactly the eleven real nets fold into a cube', () {
    final random = Random(6);
    final found = <String>{};
    for (var i = 0; i < 20000; i++) {
      final net = randomNet(random);
      if (foldCube(net) == null) continue;
      // Count turned and flipped copies once.
      found.add(
        ([
          for (var q = 0; q < 4; q++) ...[
            gridCode(turned(net, q)),
            gridCode(turned(mirrored(net), q)),
          ],
        ]..sort()).first,
      );
    }
    expect(found, hasLength(11));
  });

  test('only one cube or net is right', () {
    final random = Random(8);
    for (var i = 0; i < 800; i++) {
      final level = 1 + i % 4;
      final q = questionFor(Topic.nets, level, random);
      expect(q.choices!.toSet(), hasLength(4));
      if (level < 3) {
        final cubes = q.choices!.where((c) {
          final cells = holesFrom(c.substring(2));
          return foldCube(cells) != null;
        });
        expect(cubes, [q.answer]);
        continue;
      }
      final squares = [
        for (final s in q.row!.single.substring(2).split(','))
          [for (final v in s.split('.')) int.parse(v)],
      ];
      final faces = foldCube([for (final s in squares) (s[0], s[1])])!;
      final square = {for (var k = 0; k < 6; k++) squares[k][2]: k};
      final possible = q.choices!.where((c) {
        final [t, f, r] = [
          for (final m in c.substring(2).split('.')) square[int.parse(m)]!,
        ];
        return canShow(faces, t, f, r);
      });
      expect(possible, [q.answer]);
    }
  });

  test('the worked cube examples are true', () {
    // Ring and box sit two apart in the example net, so they are opposite.
    final faces = foldCube([(1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (1, 3)])!;
    final marks = [4, 0, 1, 2, 3, 5];
    final at = {for (var i = 0; i < 6; i++) marks[i]: faces[i]};
    expect(at[0], (-at[2]!.$1, -at[2]!.$2, -at[2]!.$3));
    expect(
      canShow(faces, marks.indexOf(4), marks.indexOf(1), marks.indexOf(2)),
      isTrue,
    );
    expect(
      foldCube([(1, 0), (0, 1), (1, 1), (2, 1), (1, 2), (1, 3)]),
      isNotNull,
    );
  });

  test('nothing repeats until everything has been seen', () async {
    final store = await freshStore();
    final random = Random(5);
    final bank = passages.first;
    final told = <String>{};
    for (var i = 0; i < bank.length ~/ 2; i++) {
      for (final story in fresh(bank, storyId, store.seen, random, 2)) {
        expect(told.add(story.title), isTrue);
        await store.recordSeen(storyId(story));
      }
    }
    // The one left over comes first, then old favourites.
    final next = fresh(bank, storyId, store.seen, random, 2);
    expect(told.contains(next.first.title), isFalse);
    expect(next.toSet(), hasLength(2));
  });

  test('the weekly goal pays out once a day and brings a star', () async {
    final store = await freshStore();
    // Monday 4 January 2027.
    DateTime day(int d) => DateTime(2027, 1, d, 17);
    expect((await store.recordPlay(day(4)))!.coins, dayCoins);
    expect(await store.recordPlay(day(4)), isNull);
    await store.recordPlay(day(5));
    await store.recordPlay(day(7));
    final reward = (await store.recordPlay(day(10)))!;
    expect(reward.goalMet, isTrue);
    expect(reward.player!.name, 'Blaze');
    expect(store.squad.last.name, 'Blaze');
    expect(store.coins, 4 * dayCoins + goalCoins);
    expect(store.goodWeeks, 1);
    // A new week starts from nothing and keeps what was won.
    expect(store.daysPlayed(day(11)), 0);
    expect(store.owned, contains('Blaze'));
    expect(earnedBadges(store), contains('Goal getter'));
    expect(earnedBadges(store), isNot(contains('New signing')));
  });

  testWidgets('reading practice shows the story with its questions', (
    tester,
  ) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(
          store: store,
          kind: RoundKind.training,
          topic: Topic.reading,
        ),
      ),
    );
    await playRound(tester, right: true);
    expect(find.text('You got 8 out of 8'), findsOneWidget);
  });

  testWidgets('my squad lists owned and locked players', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await store.addCoins(100);
    await store.sign(transferMarket.first);
    await tester.pumpWidget(MaterialApp(home: SquadScreen(store: store)));
    expect(find.text('6 players'), findsOneWidget);
    expect(find.text('Blaze'), findsOneWidget);
  });

  test('a topic gets harder with success and easier with mistakes', () async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    expect(store.level(Topic.time), 1);
    for (var i = 0; i < 3; i++) {
      await store.recordSkill(Topic.time, true);
    }
    expect(store.level(Topic.time), 2);
    await store.recordSkill(Topic.time, false);
    expect(store.level(Topic.time), 2);
    await store.recordSkill(Topic.time, false);
    expect(store.level(Topic.time), 1);
    expect(store.level(Topic.money), 1);
  });

  test('signing a player costs coins and improves the squad', () async {
    final store = await freshStore();
    await store.addCoins(100);
    final russo = transferMarket.firstWhere((p) => p.name == 'Russo');
    final watkins = transferMarket.firstWhere((p) => p.name == 'Watkins');

    expect(await store.sign(russo), isFalse);
    expect(await store.sign(watkins), isTrue);
    expect(await store.sign(watkins), isFalse);
    expect(store.coins, 20);
    expect(store.squad.last.name, 'Watkins');
    expect(store.rating, greaterThan(50));
  });

  test(
    'a season plays fairly, promotes the winner and keeps trophies',
    () async {
      for (var round = 0; round < roundsPerSeason; round++) {
        final teams = fixtures(round).expand((f) => [f.$1, f.$2]);
        expect(teams.toSet(), hasLength(teamCount));
      }
      final opponents = [for (var r = 0; r < 5; r++) fixtures(r).first.$2];
      expect(opponents.toSet(), hasLength(5));

      final store = await freshStore();
      for (var i = 0; i < roundsPerSeason; i++) {
        await store.recordMatch(5, 0, Random(i));
      }
      expect(store.season.finished, isTrue);
      expect(store.season.position, 1);
      expect(store.season.rows.every((r) => r.played == 5), isTrue);
      expect(store.trophies, 1);

      // A finished season ignores further results.
      await store.recordMatch(5, 0);
      expect(store.played, 5);

      await store.startNextSeason();
      expect(store.season.division, 1);
      expect(store.season.round, 0);
    },
  );

  testWidgets('a child can sign a player from the market', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await store.addCoins(60);
    await tester.pumpWidget(MaterialApp(home: MarketScreen(store: store)));
    final button = find.byKey(const Key('sign-Ramsdale'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tap(tester, 'Sign');
    await tester.pumpAndSettle();
    expect(find.text('NEW SIGNING!'), findsOneWidget);
    await tap(tester, 'Brilliant!');
    await tester.pumpAndSettle();
    expect(find.text('NEW SIGNING!'), findsNothing);
    expect(store.owned, {'Ramsdale'});
    expect(store.coins, 10);
  });

  testWidgets('badges unlock and show in the cabinet', (tester) async {
    final store = await freshStore();
    expect(earnedBadges(store), isEmpty);
    await store.recordMatch(3, 0, Random(1));
    expect(earnedBadges(store), {'First whistle', 'Winner', 'Brick wall'});
    await tester.pumpWidget(MaterialApp(home: TrophiesScreen(store: store)));
    expect(find.text('3 of ${badges.length} badges'), findsOneWidget);
  });

  testWidgets('music stops during a round and returns after', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    expect(Music.shouldPlay, isTrue);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(store: store, kind: RoundKind.training),
      ),
    );
    expect(Music.shouldPlay, isFalse);
    await tester.pumpWidget(const SizedBox());
    expect(Music.shouldPlay, isTrue);
  });

  testWidgets('a match answer shows a replay that can be skipped', (
    tester,
  ) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(store: store, kind: RoundKind.match),
      ),
    );
    await tap(tester, 'Kick off');
    final state = tester.state<RoundScreenState>(find.byType(RoundScreen));
    await readExample(tester);
    await answer(tester, state.questions.first, right: true);
    await tester.pump();
    expect(find.text('Tap to skip'), findsOneWidget);
    expect(find.text('0 - 0'), findsOneWidget);
    await tester.pump(Shot.duration * .7);
    expect(find.text('GOAL!'), findsWidgets);
    await tester.tap(find.text('Tap to skip'));
    await tester.pump();
    expect(find.text('Tap to skip'), findsNothing);
    expect(find.text('Next'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
