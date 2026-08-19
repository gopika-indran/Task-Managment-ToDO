# Task Manager — Flutter + Firestore + Offline-First Storage

A task manager built with an **offline-first architecture**: the UI always
reads from local Hive storage, and Firestore syncs in the background
whenever the device is online.

## Features

- Create / edit / delete tasks, mark complete/incomplete, view details
- Each task has: id, title, description, priority, due date, completion
  status, created date
- Firestore as the remote data source, with loading / empty / error states
  and graceful handling of network failures
- Hive for local persistence — tasks survive app restarts and the app is
  fully usable offline
- Automatic background sync when connectivity returns (push local changes,
  pull remote changes, last-write-wins conflict resolution on `updatedAt`)
- Local search (by title), filter (All / Completed / Pending), and sort
  (Due Date / Priority / Created Date) — no Firestore calls involved
- Sync indicator in the app bar (Synced / Syncing / Offline) + a dismissible
  banner for sync errors
- Form validation on the Add/Edit screen
- Light + dark theme (Material 3)

## Architecture

```
lib/
  models/          Task + enums (priority, filter, sort, sync status)
  services/
    local_storage_service.dart   Hive CRUD (source of truth for the UI)
    firestore_service.dart       Firestore CRUD + live snapshot stream
    connectivity_service.dart    Online/offline stream (connectivity_plus)
    sync_service.dart            Push/pull orchestration, conflict resolution
  providers/
    task_provider.dart           ChangeNotifier — all business logic lives
                                  here; screens only read state / call methods
  screens/         task_list, add_edit, task_detail
  widgets/         task_tile, filter_sort_bar, sync_indicator, state_views
  theme/           app_theme.dart
```

Business logic is intentionally kept out of widgets — `TaskProvider` is the
only place that talks to `LocalStorageService`, `FirestoreService`, and
`SyncService`. Widgets are presentation-only.

### How offline-first sync works

1. Every create/edit/delete/toggle writes to Hive **immediately** and marks
   the task `pendingCreate` / `pendingUpdate` / `pendingDelete`. The UI
   updates instantly regardless of connectivity.
2. `SyncService.pushPendingChanges()` flushes any pending local writes to
   Firestore whenever the app is online (called right after every local
   write, and whenever connectivity comes back).
3. A live Firestore listener merges incoming remote changes into Hive.
   Merges use `updatedAt` (last-write-wins) and never clobber a task that
   still has unsynced local changes.
4. If a push fails (e.g. Firestore rejects it, or the network drops
   mid-request), the task is marked `error` and retried on the next sync
   pass — nothing is lost.

## Setup

```bash
flutter pub get
```

### Connect Firebase (required for cloud sync)

This repo ships with a **placeholder** `lib/firebase_options.dart`. The app
will still build and run fully offline without real Firebase config (see
the try/catch in `main.dart`), but to enable Firestore sync:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This regenerates `lib/firebase_options.dart` with your project's real keys
and registers the platforms you target (Android/iOS/web/macOS).

Then, in the Firebase console, create a Cloud Firestore database and (for
local testing) apply the rules in `firestore.rules` — open read/write with
no auth. **Lock these down before production** since this build doesn't
include Authentication (listed as an optional bonus feature).

### Run

```bash
flutter run
```

### Test

```bash
flutter test
```

## Notes / trade-offs

- No `build_runner`/codegen dependency: the Hive `TypeAdapter` for `Task`
  is hand-written in `lib/models/task.dart` so the project builds without
  running code generation.
- Task IDs are client-generated UUIDs, so a task created offline can be
  fully used (edited, viewed, deleted) before it's ever synced.
- Firebase Authentication, FCM, and widget/unit test coverage beyond the
  model layer were left out as they were listed as optional bonus items —
  the codebase is structured so they can be added without restructuring
  (e.g. scoping the Firestore `tasks` collection per `uid` once Auth is
  added).
