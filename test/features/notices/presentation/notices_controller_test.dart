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

    expect(repository.saves, ['read a']);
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
    repository.failing.add('read a');

    final results = await Future.wait([
      controller.markRead('a'),
      controller.markRead('c'),
    ]);

    expect(results, [false, true]);
    expect(unread(), {'a'});
  });

  test('Mark all read wins over an earlier save that failed', () async {
    repository.failing.add('read a');
    final one = controller.markRead('a');
    final all = controller.markAllRead();

    await one;
    expect(unread(), isEmpty);
    await all;
    expect(unread(), isEmpty);
  });

  test('a read notice can be marked unread', () async {
    expect(await controller.markUnread('b'), isTrue);

    expect(repository.saves, ['unread b']);
    expect(unread(), {'a', 'b', 'c'});
  });

  test('a failed mark as unread turns the notice read again', () async {
    repository.failSaves = true;
    final saving = controller.markUnread('b');
    expect(unread(), {'a', 'b', 'c'});

    expect(await saving, isFalse);
    expect(unread(), {'a', 'c'});
  });

  test('undo during a save reaches the server second', () async {
    repository.pendingSave = Completer<void>();
    final swipe = controller.markRead('a');
    final undo = controller.markUnread('a');
    await pumpEventQueue();

    // The screen has the final state, but the undo waits its turn.
    expect(unread(), {'a', 'c'});
    expect(repository.saves, ['read a']);

    repository.pendingSave!.complete();
    expect(await Future.wait([swipe, undo]), [true, true]);
    expect(repository.saves, ['read a', 'unread a']);
    expect(unread(), {'a', 'c'});
  });

  test('a failed save that was already undone is not reported', () async {
    repository.failing.add('read a');

    final results = await Future.wait([
      controller.markRead('a'),
      controller.markUnread('a'),
    ]);

    expect(results, [true, true]);
    expect(unread(), {'a', 'c'});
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
