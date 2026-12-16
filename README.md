# Notice 101

A small notice board for students, in English and Bangla. Unread notices stand out, tapping one opens it in place and marks it read at once, and a failed save rolls back with a Retry.

Built with Flutter. The data comes from a mock API, so no server or API key is needed.

## Screens

| Notices | Notice opened | Save failed |
|:---:|:---:|:---:|
| <img src="docs/screenshots/notices.png" width="230" alt="Notices list"> | <img src="docs/screenshots/notice-opened.png" width="230" alt="A notice opened in place"> | <img src="docs/screenshots/save-failed.png" width="230" alt="Notice unread again, with Retry"> |

| Loading | Empty | Error |
|:---:|:---:|:---:|
| <img src="docs/screenshots/loading.png" width="230" alt="Skeleton loading"> | <img src="docs/screenshots/empty.png" width="230" alt="No notices yet"> | <img src="docs/screenshots/error.png" width="230" alt="Couldn't load notices, with Retry"> |

| All caught up | Swipe with Undo | Dark mode | Bangla |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/all-caught-up.png" width="180" alt="No unread notices"> | <img src="docs/screenshots/swipe-undo.png" width="180" alt="Marked as unread, with Undo"> | <img src="docs/screenshots/dark-mode.png" width="180" alt="Dark mode"> | <img src="docs/screenshots/bangla.png" width="180" alt="Bangla"> |

**Screen recording:** [docs/demo.mp4](docs/demo.mp4) (30 seconds). Waiting time was cut, some results are held on screen longer, and grey dots were added to show taps.

All captured on the iPhone 17 simulator.

## How to run

You need Flutter 3.47.5 or later (Dart 3.13.4).

```bash
flutter pub get
flutter run
```

Generated files are committed, so there is no build step. After changing a provider, a model or a translation key, run:

```bash
dart run build_runner build
dart run easy_localization:generate -S assets/translations -f keys -O lib/app/localization -o locale_keys.g.dart
```

To check the code:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## How to see each state

| State | What to do |
|---|---|
| Loading | Open the app. Skeletons show for the mock API's 5-second delay. |
| Empty | In `lib/core/network/mock_api_adapter.dart`, comment out the line marked "To see the empty state", then restart the app. |
| Error | Turn off the internet and open the app. Reconnect and tap Retry. Or use ⋮ → **Reload and fail once**. |
| Save failed | ⋮ → **Fail the next save**, then open an unread notice. |
| All caught up | Tap **Mark all read**, then the **Unread** chip. |

The two failure switches appear only in debug builds.

## Features

- All and Unread filters, an unread count, and pull to refresh
- Open a notice in place; opening it marks it read
- Mark all read
- Instant updates with rollback and Retry, and protection against double taps
- Read state that survives an app restart
- English and Bangla, light and dark mode
- Bonus: category chips, swipe to mark read or unread with Undo, and an attachment chip

## Project structure

```
lib/
  app/                  Theme, router, translations, and the wiring between layers
  core/                 Mock API, and opening links
  features/notices/
    data/               API calls, JSON models, saved read state
    domain/             Notice, NoticeBoard and the repository interface
    presentation/       Controllers, screen and widgets
```

The presentation layer uses only the `NoticesRepository` interface in `domain`. `app/di` connects that interface to the real implementation, so screens never import the data layer.

## Key decisions

- **The mock API sits under Dio.** It is an `HttpClientAdapter`, so the rest of the app makes normal HTTP calls. Moving to a real server means removing the adapter and setting a base URL.
- **Loads take 5 seconds, saves half a second.** The brief mentions both delays. Five seconds makes the skeletons easy to check, and a short save keeps the rollback quick to see.
- **Rollback removes one change instead of restoring an old copy.** The controller keeps the last saved notices and puts unsaved changes on top. If one save fails, only that change goes, so other taps are not lost.
- **Saves run one at a time.** A swipe and its Undo always reach the server in the right order.
- **The phone saves read state only after the server accepts it.** A failed save leaves nothing to clean up.
- **Unread is never shown by colour alone.** Unread notices also have a bold title and a "New" label.
- **An opened notice stays in the Unread list until it is closed.** Otherwise it would vanish while being read.
- **Filtering happens in the app.** The mock API supports `?filter=unread`, but all notices are already loaded, so changing a chip is instant.
- **Times use the server's clock.** The mock's `server_time` is fixed, so "2 h ago" looks the same on every run and does not depend on the phone's clock.
- **One extra endpoint.** `POST /notices/{id}/unread` is not in the brief. Swiping to unread needs it.

## What I cut

- **Offline reading.** Only read state is saved on the phone. Without internet, opening the app shows the error view.
- **A theme switch in the app.** It follows the phone's light or dark setting.
- **Combined filters.** One chip is selected at a time, so "Unread" and "Exams" cannot be used together.

## With more time

- Save the notices on the phone, so they can be read offline
- Send failed saves again when the connection returns
- Add integration tests, and run all checks on every pull request
- Test on real phones and older Android versions
- Add search and load notices in pages, for a longer list

## AI usage

I built this project with Claude Code. It wrote the code, tests and documentation from my prompts. I worked one branch at a time, asked about the parts I wanted to understand, and committed and merged each branch myself.

[docs/AI_PROMPTS.md](docs/AI_PROMPTS.md) has a prompt for each part of the app. They were written after the app was finished and are not a transcript of the original chat.
