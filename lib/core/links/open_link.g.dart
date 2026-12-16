// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_link.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A provider, so tests can replace it and never open a real browser.

@ProviderFor(openLink)
final openLinkProvider = OpenLinkProvider._();

/// A provider, so tests can replace it and never open a real browser.

final class OpenLinkProvider
    extends $FunctionalProvider<OpenLink, OpenLink, OpenLink>
    with $Provider<OpenLink> {
  /// A provider, so tests can replace it and never open a real browser.
  OpenLinkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openLinkProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openLinkHash();

  @$internal
  @override
  $ProviderElement<OpenLink> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OpenLink create(Ref ref) {
    return openLink(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OpenLink value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OpenLink>(value),
    );
  }
}

String _$openLinkHash() => r'c04ec30635cbdf7913413c5ea1f401de36e3a7d2';
