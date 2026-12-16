# AI prompts

These prompts describe how to build Notice 101 with an AI assistant, one branch at a time. They were written after the app was finished, with AI help. They are not a transcript of the original chat.

## 1. Planning

> Read the attached brief. List the must-haves, the bonus items and anything that is unclear or contradictory. Then split the work into small branches that can each be reviewed and merged alone, in the order they depend on each other. Do not write code yet.

> Rules for the whole project: one branch per part and one commit per branch. I make every commit myself. Before each commit, the code must be formatted, `flutter analyze` must be clean and all tests must pass. Keep the code simple, and comment only on why something is done.

## 2. App foundation

> Set up the app with `flutter_riverpod` and code generation, `go_router`, `dio`, `freezed` and `easy_localization`. Use feature folders with `data`, `domain` and `presentation`. Screens must never import the data layer.

> Build light and dark themes from the brief's four colours. Keep all colours and spacing in the theme. Check that text has enough contrast, and use a darker teal for text if the brand teal is too light.

> Support English and Bangla from the start, with no hard-coded text. Add a test that fails if the two translation files have different keys.

## 3. Mock API

> Build the mock API as a Dio `HttpClientAdapter`, so the rest of the app makes normal HTTP calls and a real server can replace it later. Serve 12 notices from a local JSON file. Loads take 5 seconds and saves take half a second.

> Keep read flags in memory, so a GET after a successful POST returns the new state. Do not use random errors. Add a switch that makes the next load fail once, and another for the next save. Requests must also fail when the phone is offline.

> Test every endpoint, the unread filter, an unknown notice ID, both failure switches and reconnecting after being offline.

## 4. Notices data

> Put a `NoticesRepository` interface in `domain` and its implementation in `data`. Turn network, JSON and storage errors into one exception type, so the screen never sees a raw error.

> Save read state on the phone so it survives a restart, but only after the server accepts the change. Two saves at the same time must not overwrite each other. Test restarts, failed saves and broken JSON.

## 5. Notices list

> Build the notices screen with loading, empty and error states, following the wireframes. Use skeletons for loading and a Retry button for errors. A failed pull to refresh must keep the current list on screen.

> Add All and Unread chips and an unread count. Unread must be clear without relying on colour: use a bold title and a "New" label too. When nothing is unread, show "You're all caught up".

> Check the screen with large text on a small phone, with a screen reader, in dark mode and in Bangla. Dates and numbers must follow the selected language.

## 6. Mark as read

> Opening a notice expands it in place and marks it read immediately, before the save finishes. If the save fails, make it unread again and show a snackbar with Retry. Do the same for Mark all read.

> Rolling back must undo only the change that failed, not other changes made at the same time. Ignore double taps. A refresh that finishes during a save must not bring back old read state. Write a test for each of these cases.

> With the Unread filter on, keep an opened notice in the list until the user closes it, so it does not disappear while being read.

## 7. Bonus features

> Add category chips in the same row as All and Unread, with one selected at a time.

> Let the user swipe a notice to mark it read or unread, with Undo. Saves must reach the server in order, so an Undo never arrives before the change it reverses. Give screen reader users the same action without a swipe.

> Show an attachment chip when a notice has a link. Open web links only, and show a friendly message if the link cannot be opened.

## 8. App icon and release check

> Design a simple logo from the brief's colours that stays clear at small sizes. Create icons for Android and iOS, including adaptive, themed, dark and tinted versions, and a matching launch screen for light and dark mode.

> Build and run the Android release version, not only debug. Find and fix anything that behaves differently.

## 9. Final review

> Compare the finished app with the brief, one requirement at a time. Point to the code for each one, and list anything missing or different.

> Write a README with how to run the app, how to see each state, the key decisions, what was cut and what comes next. Add a screenshot of every screen and a 30-second recording. Be honest about anything that was not tested.
