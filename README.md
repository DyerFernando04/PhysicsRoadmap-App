# Physics Roadmap — native tracker preview (v0.1.0)

Offline-first physics learning tracker built in Flutter/Dart. Windows x64 cloud build, no local SDK required. The web project remains independent.

## Included

- Original web curriculum: 56 courses, 231 blocks, 489 units, 2,679 topics, 4 paths, 6 level labels (level 05 is planned only). Exact original JSON records and IDs, not a rewritten syllabus.
- Search by course or topic, level filter, course progress, prerequisites, prior knowledge, pending/completed filters, bookmarks, resume, predefined/custom paths.
- Study sessions, goal history and study/rest days, current/longest streak, 52-week activity, 7/30/90-day statistics, 13 achievements.
- System/light/dark theme, optional initial setup, local persistence, JSON export/import and reset. Web backup v1 supported, with IANA time zone preservation where recognized. First run detects OS zone, falls back to OS-local time if unavailable.

## Build

Push to `main`; Actions > Build Physics Roadmap (Windows) > latest successful run > Artifacts > `PhysicsRoadmap-v0.1.0-Windows-x64`. Extract all files, run physics_roadmap.exe. GitHub's Windows runner installs Flutter 3.50.1, creates a scaffold in a temporary directory, copies source/assets, runs analyzer and tests, builds and packages the application. The two initial workflow fixes are retained. No need for Flutter, Dart, Node, or any development toolchain locally. This is an unsigned development preview; Windows trust policies may block it. Do not disable security to run it. Release distribution is a later decision.

## Data and performance

The compact curriculum is bundled as one asset and decoded once at startup; topic/course lookup maps and search strings are precomputed. Search and histories show 40 rows at a time; only the active page and selected course are displayed. Activity uses a date index, and goal lookup is binary search. No remote fetching or webview. Performance targets are not measured yet.

The tracker stores a versioned JSON snapshot in the OS application-support directory, using a temporary file and rename for writes, serialized in a queue. Restores/resets retain the previous file as `progress.json.recovery`; export a backup before replacing or updating. Do not run two copies at once. If storage cannot be opened, automatic saving is blocked until recovery. SQLite is deliberately deferred until exercise/notes storage; storage is isolated in `lib/data/storage.dart`. The web's backup size limit (5 MiB) is retained. If timezone detection falls back to `local`, the export is compatible with the native importer but may require normalization before importing into the old web app. Android file export currently copies JSON to clipboard; Android/Linux builds are not validated yet.

## Validation

Seven Dart/Flutter tests are included (catalog, prior knowledge, goals, backup, streak, desktop/mobile navigation). The authoring environment lacks Flutter; CI must run them and the Windows build. No executable is included in this source archive. Verify actual device persistence, restore, navigation, responsive layout and Smart App Control behavior. This preview reproduces the core web tracker, not every visual detail. Full academic theory, exercises, simulations, content-pack manager, SQLite, Linux and Android builds remain future work. Curriculum is draft and not accreditation or mastery certification.
