import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning_champion/badges.dart';
import 'package:learning_champion/league.dart';
import 'package:learning_champion/main.dart';
import 'package:learning_champion/players.dart';
import 'package:learning_champion/questions.dart';
import 'package:learning_champion/screens/market.dart';
import 'package:learning_champion/screens/round.dart';
import 'package:learning_champion/screens/trophies.dart';
import 'package:learning_champion/sfx.dart';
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
    await tap(tester, 'Next');
    await tester.pumpAndSettle();
    await tap(tester, 'Save my club');
    await tester.pumpAndSettle();
    expect(find.text('Hi Sam!'), findsOneWidget);

    await tap(tester, 'Training');
    await tester.pumpAndSettle();
    await playRound(tester, right: true);
    expect(find.text('You got 10 out of 10'), findsOneWidget);
    expect(find.text('New badge: Ten out of ten!'), findsOneWidget);
    expect(store.coins, 10);
    await tap(tester, 'Back to the club');
    await tester.pumpAndSettle();

    await tap(tester, 'Match day');
    await tester.pumpAndSettle();
    await playRound(tester, right: true);
    expect(find.text('You won: 5 - 0'), findsOneWidget);
    expect(store.coins, 30);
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
    for (final digit in '${state.questions.first.answer}'.split('')) {
      await tap(tester, digit);
    }
    await tester.ensureVisible(find.byIcon(Icons.check));
    await tester.tap(find.byIcon(Icons.check));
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
