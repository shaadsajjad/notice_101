import 'package:shared_preferences/shared_preferences.dart';

/// Saves what the student marked as read or unread, so it survives a restart.
class ReadFlagsStore {
  new(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _readKey = 'read_notice_ids';
  static const _unreadKey = 'unread_notice_ids';

  /// Notice ID to read flag. Kept after the first read, so two quick saves
  /// change the same map and cannot overwrite each other.
  Map<String, bool>? _flags;

  /// Notices the student never changed are not in the map.
  Future<Map<String, bool>> load() async {
    final read = await _preferences.getStringList(_readKey);
    final unread = await _preferences.getStringList(_unreadKey);
    return _flags ??= {
      for (final id in read ?? const <String>[]) id: true,
      for (final id in unread ?? const <String>[]) id: false,
    };
  }

  Future<void> save(Iterable<String> ids, {required bool isRead}) async {
    final flags = await load();
    for (final id in ids) {
      flags[id] = isRead;
    }
    await _preferences.setStringList(_readKey, _idsWith(flags, isRead: true));
    await _preferences.setStringList(
      _unreadKey,
      _idsWith(flags, isRead: false),
    );
  }

  List<String> _idsWith(Map<String, bool> flags, {required bool isRead}) => [
    for (final MapEntry(:key, :value) in flags.entries)
      if (value == isRead) key,
  ];
}
