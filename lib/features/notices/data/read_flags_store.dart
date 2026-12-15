import 'package:shared_preferences/shared_preferences.dart';

/// Saves the IDs of read notices on the phone, so they survive a restart.
class ReadFlagsStore {
  new(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _key = 'read_notice_ids';

  /// Kept after the first read, so two quick saves add to the same set and
  /// cannot overwrite each other.
  Set<String>? _ids;

  Future<Set<String>> load() async {
    final saved = await _preferences.getStringList(_key);
    return _ids ??= {...?saved};
  }

  Future<void> add(Iterable<String> ids) async {
    final all = await load();
    all.addAll(ids);
    await _preferences.setStringList(_key, all.toList());
  }
}
