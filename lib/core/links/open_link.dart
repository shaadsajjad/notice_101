import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'open_link.g.dart';

/// Opens a web link outside the app. Returns false if it could not be opened.
typedef OpenLink = Future<bool> Function(String url);

/// A provider, so tests can replace it and never open a real browser.
@riverpod
OpenLink openLink(Ref ref) => _openInBrowser;

Future<bool> _openInBrowser(String url) async {
  final uri = Uri.tryParse(url);
  // The link comes from the server, so anything but a web address is refused.
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    return false;
  }
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}
