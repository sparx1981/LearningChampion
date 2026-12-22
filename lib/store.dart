import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'league.dart';
import 'maths.dart';
import 'players.dart';

/// Days to play each week to meet the learning goal.
const weeklyGoal = 4;

/// Right answers a round needs before the day counts.
const rightForADay = 3;
const dayCoins = 5;
const goalCoins = 30;

/// Right answers in a mock test before it can win the week's cup.
const cupPassMark = 10;
const cupCoins = 30;
const bestCoins = 20;

/// What a finished mock test earned.
class CupResult {
  const CupResult({this.coins = 0, this.wonCup = false, this.newBest = false});

  final int coins;
  final bool wonCup;
  final bool newBest;
}

/// What the first round of a day earns on top.
class DayReward {
  const DayReward(this.coins, {this.goalMet = false, this.player});

  final int coins;
  final bool goalMet;
  final Player? player;
}

String _date(DateTime d) => '${d.year}-${d.month}-${d.day}';

String _monday(DateTime d) =>
    _date(DateTime(d.year, d.month, d.day - (d.weekday - 1)));

/// Everything the app remembers. It stays on the device.
class Store {
  Store(this._prefs);

  final SharedPreferences _prefs;

  static Future<Store> load() async =>
      Store(await SharedPreferences.getInstance());

  String? get name => _prefs.getString('name');
  int get age => _prefs.getInt('age') ?? 9;
  int get coins => _prefs.getInt('coins') ?? 0;
  int get wins => _prefs.getInt('wins') ?? 0;
  int get played => _prefs.getInt('played') ?? 0;
  int get trophies => _prefs.getInt('trophies') ?? 0;
  int get perfects => _prefs.getInt('perfects') ?? 0;
  int get cleanSheets => _prefs.getInt('cleanSheets') ?? 0;
  bool get musicOff => _prefs.getBool('musicOff') ?? false;

  String get clubName => _prefs.getString('club') ?? '$name FC';
  int get kit => _prefs.getInt('kit') ?? 0;
  bool get hasClub => _prefs.containsKey('club');
  bool get muted => _prefs.getBool('muted') ?? false;

  Set<String> get owned => (_prefs.getStringList('owned') ?? []).toSet();
  bool get toured => _prefs.getBool('toured') ?? false;
  Future<void> setToured() => _prefs.setBool('toured', true);

  /// Weeks in which the learning goal was met.
  int get goodWeeks => _prefs.getInt('goodWeeks') ?? 0;

  List<String> _daysThisWeek(DateTime now) =>
      _prefs.getString('week') == _monday(now)
      ? _prefs.getStringList('days') ?? []
      : [];

  int daysPlayed(DateTime now) => _daysThisWeek(now).length;

  /// Notes that a round was finished. Returns null if today already counted.
  Future<DayReward?> recordPlay(DateTime now) async {
    final days = _daysThisWeek(now);
    if (days.contains(_date(now))) return null;
    final next = [...days, _date(now)];
    await _prefs.setString('week', _monday(now));
    await _prefs.setStringList('days', next);
    if (next.length != weeklyGoal) {
      await addCoins(dayCoins);
      return const DayReward(dayCoins);
    }
    final weeks = goodWeeks + 1;
    await _prefs.setInt('goodWeeks', weeks);
    await addCoins(dayCoins + goalCoins);
    Player? joined;
    for (final (at, player) in specials) {
      if (at == weeks && !owned.contains(player.name)) joined = player;
    }
    if (joined != null) {
      await _prefs.setStringList('owned', [...owned, joined.name]);
    }
    return DayReward(dayCoins + goalCoins, goalMet: true, player: joined);
  }

  /// Cup Finals won, and the best mock test score so far.
  int get cups => _prefs.getInt('cups') ?? 0;
  int get bestMock => _prefs.getInt('bestMock') ?? 0;

  bool wonCupThisWeek(DateTime now) =>
      _prefs.getString('cupWeek') == _monday(now);

  /// The first good enough mock test each week wins the cup, with more coins
  /// for beating the best score.
  Future<CupResult> recordMock(int right, DateTime now) async {
    final best = bestMock;
    if (right > best) await _prefs.setInt('bestMock', right);
    final newBest = best > 0 && right > best;
    if (right < cupPassMark || wonCupThisWeek(now)) {
      return CupResult(newBest: newBest);
    }
    final coinsWon = cupCoins + (newBest ? bestCoins : 0);
    await _prefs.setString('cupWeek', _monday(now));
    await _prefs.setInt('cups', cups + 1);
    await addCoins(coinsWon);
    return CupResult(coins: coinsWon, wonCup: true, newBest: newBest);
  }

  List<Player> get squad => bestSquad(owned);
  int get rating => teamRating(squad);

  Season get season {
    final raw = _prefs.getString('season');
    return raw == null
        ? Season()
        : Season.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// How often each times table fact still needs practice.
  Map<String, int> get weights {
    final raw = _prefs.getString('weights');
    return raw == null ? {} : Map<String, int>.from(jsonDecode(raw) as Map);
  }

  /// Kinds of puzzle already explained with an example.
  Set<String> get taught => (_prefs.getStringList('taught') ?? []).toSet();

  Future<void> setTaught(String kind) =>
      _prefs.setStringList('taught', [...taught, kind]);

  /// Bank entries already asked, oldest first.
  List<String> get seen => _prefs.getStringList('seen') ?? [];

  Future<void> recordSeen(String id) =>
      _prefs.setStringList('seen', [...seen.where((s) => s != id), id]);

  /// Level and run of right (or, below zero, wrong) answers for each topic.
  Map<String, List<int>> get _skills {
    final raw = _prefs.getString('skills');
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).map(
      (topic, value) => MapEntry(topic, List<int>.from(value as List)),
    );
  }

  int get _startLevel => age >= 11 ? 3 : (age == 10 ? 2 : 1);

  int level(Topic topic) => _skills[topic.name]?[0] ?? _startLevel;

  /// Three right in a row moves a topic up a level; two wrong moves it down.
  Future<void> recordSkill(Topic topic, bool correct) {
    final all = _skills;
    var [level, run] = all[topic.name] ?? [_startLevel, 0];
    run = correct ? max(run, 0) + 1 : min(run, 0) - 1;
    if (run >= 3 && level < maxLevel) {
      level++;
      run = 0;
    } else if (run <= -2 && level > 1) {
      level--;
      run = 0;
    }
    all[topic.name] = [level, run];
    return _prefs.setString('skills', jsonEncode(all));
  }

  Future<void> savePlayer(String name, int age) async {
    await _prefs.setString('name', name);
    await _prefs.setInt('age', age);
  }

  Future<void> saveClub(String club, int kit) async {
    await _prefs.setString('club', club);
    await _prefs.setInt('kit', kit);
  }

  Future<void> setMuted(bool value) => _prefs.setBool('muted', value);

  Future<void> setMusicOff(bool value) => _prefs.setBool('musicOff', value);

  Future<void> recordPerfectTraining() =>
      _prefs.setInt('perfects', perfects + 1);

  Future<void> addCoins(int amount) => _prefs.setInt('coins', coins + amount);

  /// Returns false if the player is already owned or costs too much.
  Future<bool> sign(Player player) async {
    if (owned.contains(player.name) || coins < player.price) return false;
    await _prefs.setInt('coins', coins - player.price);
    await _prefs.setStringList('owned', [...owned, player.name]);
    return true;
  }

  Future<void> recordAnswer(String factKey, bool correct) {
    final all = weights;
    final next = ((all[factKey] ?? 0) + (correct ? -1 : 2)).clamp(0, 6);
    next == 0 ? all.remove(factKey) : all[factKey] = next;
    return _prefs.setString('weights', jsonEncode(all));
  }

  /// Adds the result to the league and returns the updated season.
  Future<Season> recordMatch(int scored, int conceded, [Random? random]) async {
    final current = season;
    if (current.finished) return current;
    current.playRound(scored, conceded, random ?? Random());
    await _prefs.setInt('played', played + 1);
    if (scored > conceded) await _prefs.setInt('wins', wins + 1);
    if (scored > conceded && conceded == 0) {
      await _prefs.setInt('cleanSheets', cleanSheets + 1);
    }
    if (current.finished && current.position == 1) {
      await _prefs.setInt('trophies', trophies + 1);
    }
    await _saveSeason(current);
    return current;
  }

  Future<void> startNextSeason() => _saveSeason(season.next());

  Future<void> _saveSeason(Season s) =>
      _prefs.setString('season', jsonEncode(s.toJson()));
}
