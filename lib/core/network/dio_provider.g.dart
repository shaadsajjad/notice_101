// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dio_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Shared by the mock API and the debug switch that makes it fail.

@ProviderFor(mockApiSettings)
final mockApiSettingsProvider = MockApiSettingsProvider._();

/// Shared by the mock API and the debug switch that makes it fail.

final class MockApiSettingsProvider
    extends
        $FunctionalProvider<MockApiSettings, MockApiSettings, MockApiSettings>
    with $Provider<MockApiSettings> {
  /// Shared by the mock API and the debug switch that makes it fail.
  MockApiSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockApiSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockApiSettingsHash();

  @$internal
  @override
  $ProviderElement<MockApiSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockApiSettings create(Ref ref) {
    return mockApiSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockApiSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockApiSettings>(value),
    );
  }
}

String _$mockApiSettingsHash() => r'e26b76e006a3f7e0f9e85650bd46b6ef7ec77b1d';

/// Kept alive because the mock adapter holds the read flags in memory.

@ProviderFor(dio)
final dioProvider = DioProvider._();

/// Kept alive because the mock adapter holds the read flags in memory.

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Kept alive because the mock adapter holds the read flags in memory.
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'99ba6069b73ec0a908504b8647bca9d861b6cffc';
