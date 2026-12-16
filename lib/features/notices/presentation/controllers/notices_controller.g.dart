// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads the notices and holds them for the screen.
///
/// Marking is optimistic. The screen shows the last saved notices ([_saved])
/// with the waiting changes ([_waiting]) on top. A new change is therefore
/// visible at once, and rolling back a failed one only means removing it.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Loads the notices and holds them for the screen.
///
/// Marking is optimistic. The screen shows the last saved notices ([_saved])
/// with the waiting changes ([_waiting]) on top. A new change is therefore
/// visible at once, and rolling back a failed one only means removing it.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticeBoard> {
  /// Loads the notices and holds them for the screen.
  ///
  /// Marking is optimistic. The screen shows the last saved notices ([_saved])
  /// with the waiting changes ([_waiting]) on top. A new change is therefore
  /// visible at once, and rolling back a failed one only means removing it.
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

String _$noticesControllerHash() => r'884175cfd09ce944c6adf482d4a4efe458cb9a25';

/// Loads the notices and holds them for the screen.
///
/// Marking is optimistic. The screen shows the last saved notices ([_saved])
/// with the waiting changes ([_waiting]) on top. A new change is therefore
/// visible at once, and rolling back a failed one only means removing it.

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
