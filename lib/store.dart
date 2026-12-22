import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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

  /// How often each times table fact still needs practice.
  Map<String, int> get weights {
    final raw = _prefs.getString('weights');
    return raw == null ? {} : Map<String, int>.from(jsonDecode(raw) as Map);
  }

  Future<void> savePlayer(String name, int age) async {
    await _prefs.setString('name', name);
    await _prefs.setInt('age', age);
  }

  Future<void> addCoins(int amount) => _prefs.setInt('coins', coins + amount);

  Future<void> recordAnswer(String factKey, bool correct) {
    final all = weights;
    final next = ((all[factKey] ?? 0) + (correct ? -1 : 2)).clamp(0, 6);
    next == 0 ? all.remove(factKey) : all[factKey] = next;
    return _prefs.setString('weights', jsonEncode(all));
  }

  Future<void> recordMatch({required bool won}) async {
    await _prefs.setInt('played', played + 1);
    if (won) await _prefs.setInt('wins', wins + 1);
  }
}
