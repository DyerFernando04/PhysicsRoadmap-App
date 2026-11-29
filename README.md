# Physics Roadmap — Native app

**v0.0.1 · Development preview**

A fresh Flutter/Dart implementation of the Physics Roadmap interface. Independent of the React web prototype. Windows x64 is the first build target; Linux and Android are planned.

## Build without local SDKs

Push this source directory (including `.github`) to a new GitHub repository on `main`. The workflow **Build Physics Roadmap (Windows)** runs on push and can also be dispatched manually. It installs Flutter stable on a Windows runner, generates the native scaffold in a temporary directory, overlays the committed Dart source, runs analysis and tests, builds the release, and uploads a ZIP artifact. Download the entire artifact from the workflow run page and extract it; run `physics_roadmap.exe`. Keep all DLLs and assets. No developer SDKs are needed on the user's machine; a Visual C++ runtime may be needed. See `docs/WINDOWS-RUN.txt`.

The workflow uses the current stable Flutter SDK for the first smoke build. After a successful run, pin the verified SDK version and commit the resolved lockfile/platform scaffolds before stable distribution. Workflow artifacts expire after 14 days; they are not GitHub Releases. No release is published automatically.

## Implemented

- Adaptive desktop rail and mobile bottom navigation.
- Quantum Violet light, dark and system themes (session only).
- Overview, curriculum structure preview, Settings, About and honest placeholders.
- Two widget tests for desktop/mobile navigation and theme switching.

## Not yet implemented

Actual curriculum import, SQLite/Drift, persistent settings, learning progress, practice, backup migration, Linux/Android builds, signing and public installers. Counts and level names refer to the original curriculum, not an imported dataset. The web repository and deployment are untouched.

## Source layout

`lib/app/` contains the shell and theme. `lib/features/` contains preview screens. `test/` contains widget tests. The native platform scaffolding is generated in CI for this initial milestone. No external Dart packages beyond Flutter's SDK are used.

## Next milestones

Validate Windows build and test on the actual machine, add Linux and Android CI builds, pin tooling, then import the unchanged JSON curriculum and implement persistent repositories. Preserve original topic identifiers for future backup migration. No active license is asserted by this preview; confirm the project's license before public distribution.
