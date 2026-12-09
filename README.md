# Notice 101

A small notice board on a single screen. Students see their notices, unread ones stand out, and tapping a notice opens it in place and marks it read straight away. If the save fails, the change rolls back and a snackbar offers Retry.

## How to run

Needs Flutter 3.38 (stable) / Dart 3.10.

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so codegen is not needed to run the app. After changing a model or provider, regenerate them:

```bash
dart run build_runner build --force-jit
```

`--force-jit` is needed because one dependency uses build hooks, and the default AOT build script cannot compile those yet.

Checks:

```bash
flutter analyze
dart format --set-exit-if-changed lib test
flutter test
```

## Seeing every state

| State | How to see it |
| --- | --- |
| Loading | Start the app. The mock API answers after 5 seconds, so the skeleton stays visible. |
| Empty | In `lib/features/notice/data/mock/notice_mock_server.dart`, comment out the `'notices': notices,` line in `getNotices`, then hot restart. |
| Error | Turn on airplane mode and start the app (or tap Retry). Turn it off again and tap **Retry**. In debug builds you can also use **⋮ → Fail next load**. |
| Opened in place | Tap any notice. |
| Save failed (rollback) | **⋮ → Fail next save** (debug builds only), then tap an unread notice. |
| You're all caught up | Tap **Mark all read**, then the **Unread** chip. |

The debug switches make the *next* load or save fail exactly once. The mock never fails at random.

## Structure

```
lib/
  main.dart                     composition root: prefs, locales, provider overrides
  app.dart                      MaterialApp.router, light/dark themes
  route/approute.dart           go_router config
  core/
    app_colors.dart             palette
    style.dart                  spacing, radii, AppStyle theme extension, light/dark ThemeData
    image_path.dart             image assets
    localization/               supported locales
    storage/                    SharedPreferences provider
    debug/                      one-shot "fail next load/save" switches
  features/notice/
    domain/                     Notice, NoticeFeed (freezed), NoticeRepository contract, failures
    data/
      mock/                     NoticeMockServer (in-memory) + MockNoticeAdapter (Dio adapter)
      models/                   DTOs (freezed + json_serializable)
      datasources/              remote (Dio) and local (read flags in SharedPreferences)
      repositories/             NoticeRepositoryImpl
      notice_data_providers.dart
    presentation/
      controllers/              NoticesController (optimistic updates), filter, open notice
      screens/notice_view.dart  the single screen
      widgets/                  card, skeleton, state views, header
      utils/                    relative time, Bangla digits
assets/
  mock/notices.json             12 fictional notices in English and Bangla
  translations/{en,bn}.json     all user-facing text
```

## Key decisions

- **Screens never import the data layer.** `NoticeRepository` and its provider live in `domain/`. The provider throws until `main.dart` overrides it with the data-layer implementation, so `presentation/` only ever imports `domain/` and `core/`.
- **Dio mock adapter instead of a fake class.** `MockNoticeAdapter` is a real `HttpClientAdapter`, so the app goes through Dio, JSON decoding and DTO mapping exactly as it would with a server. Swapping in a real API means removing one line.
- **The mock behaves like a network.** Before it answers, the adapter does a DNS lookup. With no internet it throws a connection error, so airplane mode really does show the error state, as the brief asks.
- **Read flags are kept in two places.** The mock server keeps them in memory, so the next `GET` reflects a save. `SharedPreferences` keeps them too, so they survive a restart even though the mock server starts fresh. On load, the flag saved on the device wins.
- **Optimistic updates with an in-flight map.** `NoticesController` flips the flag at once, then rolls back if the save fails. The same map guards against double taps, and if a pull-to-refresh lands while a save is in flight, the refresh does not undo the optimistic state.
- **Mark all read** rolls back only the notices it changed.
- **Unread stands out without colour:** a bold title, a "• New" text label, and full opacity while read notices fade to 55%. Screen readers also hear "Unread notice" or "Read notice".
- **The Unread filter is computed on the client** from the full list, so the badge, the chips and the list always agree. The open notice stays visible in the Unread filter after it is marked read, so it does not vanish while you read it. The mock API still supports `GET /notices?filter=unread`, and the repository exposes it.
- **One open notice at a time** keeps the list easy to scan. Opening another collapses the first.
- **A failed save collapses the notice** and makes it unread again, as in the wireframe. Retry opens it again.
- **Pull to refresh keeps the list.** If a refresh fails, a snackbar says so and the list stays. Only the first load (or Retry from the error screen) shows the skeleton.
- **Riverpod 3 auto-retry is turned off** (`retry: (_, _) => null`), so a failed load shows the error state at once and Retry stays the user's choice.
- **Mock dates do not go stale.** The seed file stores a time of day plus `days_ago`. The mock server turns these into full timestamps relative to now, and relative times ("2 h ago", "Yesterday") are computed from the server's `server_time`.
- **Theme:** every colour, spacing value and radius comes from `core/style.dart` through `context.colors`, `context.textStyles` and the `AppStyle` theme extension. Light and dark follow the system setting. Hind Siliguri (Google Fonts) covers both Latin and Bangla glyphs.
- **Localization:** all user-facing text is in `assets/translations`. Numbers show in Bangla digits in Bangla. Switch the language from **⋮** on the app bar; the choice is remembered.

### Bonus features done

- Category filter chips (Exams, Classes, General)
- Swipe either way to mark read or unread, with Undo
- An attachment chip when a notice has a link (tapping it copies the link)

### Mock API

| Call | Returns |
| --- | --- |
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | same shape, unread only |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }` (added for swipe) |
| `POST /notices/read-all` | `200 { updated: <count> }` |

GET answers after 5 seconds, as the States section of the brief asks; saves answer after 0.6 seconds.

## What I cut

- The attachment chip copies the link instead of opening it, to avoid adding `url_launcher`.
- No pagination: 12 notices do not need it.
- Theme mode follows the system, with no in-app toggle.
- Fonts load from Google Fonts at runtime. Offline, the app falls back to the system font.

## With more time

- Bundle the Hind Siliguri font files so the app looks the same offline.
- Queue failed saves and replay them when the connection comes back, instead of asking the user to retry.
- Golden tests for each state in light, dark, English and Bangla.
- Integration test on a device for the full open → fail → retry flow.
- Keep the relative times fresh while the screen is open, with a periodic tick.

## Tests

- `test/features/notice/notices_controller_test.dart`: optimistic read, rollback, the double-tap guard, mark-all rollback, the Unread filter keeping the open notice.
- `test/features/notice/notice_repository_test.dart`: the 12 mock notices, the unread filter, read state surviving a restart, the one-shot debug failure, and no internet.
- `test/features/notice/notice_view_test.dart`: open in place with the badge counting down, rollback with a Retry snackbar, the caught-up view, and the empty and error states.

## Screenshots and recording

<!-- TODO: add screenshots of every screen from one phone, plus the 30-second recording. -->

## AI usage log

AI was used throughout this project. Every prompt is listed in order in [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md).
