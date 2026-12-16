import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/links/open_link.dart';

void main() {
  test('refuses anything that is not a web link', () async {
    final openLink = ProviderContainer.test().read(openLinkProvider);

    for (final url in ['', 'file:///etc/hosts', 'tel:123', 'not a link']) {
      expect(await openLink(url), isFalse, reason: url);
    }
  });
}
