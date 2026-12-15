import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/di/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

import '../../../helpers/fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repository;
  late ProviderContainer container;
  late NoticesController controller;

  setUp(() async {
    repository = FakeNoticesRepository([
      buildNotice('a'),
      buildNotice('b', isRead: true),
      buildNotice('c'),
    ]);
    container = ProviderContainer.test(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    )..listen(noticesControllerProvider, (_, _) {});
    controller = container.read(noticesControllerProvider.notifier);
    await container.read(noticesControllerProvider.future);
  });

  Set<String> unread() => {
    for (final notice
        in container.read(noticesControllerProvider).requireValue.notices)
      if (!notice.isRead) notice.id,
  };

  test('a double tap saves once', () async {
    await Future.wait([controller.markRead('a'), controller.markRead('a')]);

    expect(repository.saves, ['a']);
    expect(unread(), {'c'});
  });

  test('a double tap on Mark all read saves once', () async {
    await Future.wait([controller.markAllRead(), controller.markAllRead()]);

    expect(repository.saves, ['all']);
    expect(unread(), isEmpty);
  });

  test('a failed Mark all read restores only what it changed', () async {
    repository.failSaves = true;

    expect(await controller.markAllRead(), isFalse);

    // "b" was read before, so it stays read.
    expect(unread(), {'a', 'c'});
  });

  test('a failed save does not undo another one', () async {
    repository.failSaves = true;
    final failing = controller.markRead('a');
    repository.failSaves = false;
    final working = controller.markRead('c');

    expect(await failing, isFalse);
    expect(await working, isTrue);
    expect(unread(), {'a'});
  });

  test('Mark all read wins over an earlier save that failed', () async {
    repository.failSaves = true;
    final failing = controller.markRead('a');
    repository
      ..failSaves = false
      ..pendingSave = Completer<void>();
    final all = controller.markAllRead();

    await failing;
    expect(unread(), {'a'});
    repository.pendingSave!.complete();
    await all;
    expect(unread(), isEmpty);
  });

  test('a refresh during a save does not turn the notice unread', () async {
    repository.pendingSave = Completer<void>();
    final saving = controller.markRead('a');

    await controller.refresh();
    expect(unread(), {'c'});

    repository.pendingSave!.complete();
    await saving;
    expect(unread(), {'c'});
  });
}
