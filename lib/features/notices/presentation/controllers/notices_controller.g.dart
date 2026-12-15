// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads the notices and holds them for the screen.
///
/// Marking as read is optimistic: the screen changes at once, then the change
/// is saved. If the save fails, only the notices it changed become unread
/// again.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Loads the notices and holds them for the screen.
///
/// Marking as read is optimistic: the screen changes at once, then the change
/// is saved. If the save fails, only the notices it changed become unread
/// again.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticeBoard> {
  /// Loads the notices and holds them for the screen.
  ///
  /// Marking as read is optimistic: the screen changes at once, then the change
  /// is saved. If the save fails, only the notices it changed become unread
  /// again.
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

String _$noticesControllerHash() => r'0ff9ecfd9b6453ed949da291db99969370a7e745';

/// Loads the notices and holds them for the screen.
///
/// Marking as read is optimistic: the screen changes at once, then the change
/// is saved. If the save fails, only the notices it changed become unread
/// again.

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
