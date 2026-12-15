// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads the notices and holds them for the screen.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Loads the notices and holds them for the screen.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticeBoard> {
  /// Loads the notices and holds them for the screen.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'noticesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'f0899f94e50380a4d3a44f7e3e0875941ab3030d';

/// Loads the notices and holds them for the screen.

abstract class _$NoticesController extends $AsyncNotifier<NoticeBoard> {
  FutureOr<NoticeBoard> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticeBoard>, NoticeBoard>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeBoard>, NoticeBoard>,
              AsyncValue<NoticeBoard>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
