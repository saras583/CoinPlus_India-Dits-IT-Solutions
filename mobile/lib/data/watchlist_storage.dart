import 'package:shared_preferences/shared_preferences.dart';

class WatchlistStorage {
  static const _key = 'watchlist_coin_ids';

  Future<Set<String>> load() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_key) ?? <String>[]).toSet();
  }

  Future<void> save(Set<String> ids) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_key, ids.toList());
  }
}
