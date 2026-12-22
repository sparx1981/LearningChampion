import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'league.dart';
import 'players.dart';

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
