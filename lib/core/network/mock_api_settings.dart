/// How the mock API behaves: how long it takes and whether it should fail.
///
/// There are no random errors. A debug switch sets [failNextLoad] or
/// [failNextSave], the next matching request fails once, and the flag resets.
class MockApiSettings {
  new({
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  });

  /// Long enough to see the skeletons, as the brief asks.
  final Duration loadDelay;

  /// Short, because the screen has already updated by the time a save runs.
  final Duration saveDelay;

  bool failNextLoad = false;
  bool failNextSave = false;

  /// Whether this request should fail. Asking also resets the flag.
  bool takeFailure({required bool isLoad}) {
    final shouldFail = isLoad ? failNextLoad : failNextSave;
    if (isLoad) {
      failNextLoad = false;
    } else {
      failNextSave = false;
    }
    return shouldFail;
  }
}
