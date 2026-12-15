import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Flattens nested JSON into keys such as `notices.filter.all`.
Set<String> _keys(Map<String, dynamic> json, [String prefix = '']) => {
  for (final MapEntry(:key, :value) in json.entries)
    if (value is Map<String, dynamic>)
      ..._keys(value, '$prefix$key.')
    else
      '$prefix$key',
};

Set<String> _keysOf(String language) {
  final file = File('assets/translations/$language.json');
  return _keys(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
}

void main() {
  test('English and Bangla have the same keys', () {
    expect(_keysOf('bn'), _keysOf('en'));
  });
}
