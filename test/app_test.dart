import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_champion/main.dart';
import 'package:learning_champion/questions.dart';
import 'package:learning_champion/screens/round.dart';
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

/// Plays a whole round, answering every question right or wrong.
Future<void> playRound(WidgetTester tester, {required bool right}) async {
  await tap(tester, 'Kick off');
  final state = tester.state<RoundScreenState>(find.byType(RoundScreen));
  for (final question in state.questions) {
    for (final digit in '${right ? question.answer : 1}'.split('')) {
      await tap(tester, digit);
    }
    await tester.ensureVisible(find.byIcon(Icons.check));
    await tester.tap(find.byIcon(Icons.check));
    await tester.pump();
    await tap(tester, 'Next');
  }
  await tester.pumpAndSettle();
}

void main() {
  test('every answer matches its sum', () {
    final random = Random(1);
    for (var i = 0; i < 2000; i++) {
      final a = 2 + random.nextInt(11), b = 2 + random.nextInt(11);
      expect(trainingQuestion(a, b).answer, a * b);
      final q = matchQuestion(a, b, random);
      expect(q.answer, q.prompt.contains('shares') ? b : a * b);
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
    await tap(tester, 'Start my career');
    await tester.pumpAndSettle();
    expect(find.text('Hi Sam!'), findsOneWidget);

    await tap(tester, 'Training');
    await tester.pumpAndSettle();
    await playRound(tester, right: true);
    expect(find.text('You got 10 out of 10'), findsOneWidget);
    expect(store.coins, 10);
    await tap(tester, 'Back to the club');
    await tester.pumpAndSettle();

    await tap(tester, 'Match day');
    await tester.pumpAndSettle();
    await playRound(tester, right: true);
    expect(find.text('You won: 5 - 0'), findsOneWidget);
    expect(store.coins, 30);
    expect(store.wins, 1);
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
    expect(store.weights, hasLength(10));
  });

  testWidgets('running out of time counts as a miss', (tester) async {
    final store = await freshStore();
    await store.savePlayer('Sam', 9);
    await tester.pumpWidget(
      MaterialApp(
        home: RoundScreen(store: store, kind: RoundKind.training),
      ),
    );
    await tap(tester, 'Kick off');
    await tester.pump(const Duration(seconds: 7));
    await tester.pump();
    expect(find.text('Not this time.'), findsOneWidget);
  });
}
