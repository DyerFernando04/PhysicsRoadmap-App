# Physics Roadmap — C++ edition v0.1.0
A native offline-first study tracker. Application code is C++17 and Qt 6 Widgets; no Flutter, Dart, QML, browser, Node or npm. JSON remains a data format. CMake and GitHub Actions build the application.

## Development preview
The curriculum asset is copied unchanged from the previous native edition (56 courses, 2,679 topics, 4 paths). Level 05 is planned. This implementation includes overview, curriculum search/filter, per-topic studied/prior/unchecked states, paths (including custom selection), manual study sessions, goals, streaks, heatmap, statistics, 13 achievements, themes and JSON backups. The UI is a new compact implementation, not a pixel-identical web replica. Lessons, exercises, SQLite and Android packaging remain future work. The custom path editor uses catalog order; resume/search open a course, not a scrolled topic anchor. Initial goal configuration is accessible from Overview and Settings rather than a separate onboarding wizard.

## Build without installing SDKs locally
Push main to trigger **Build Physics Roadmap (C++ Windows)**. The runner installs Qt 6.8.3 and builds/tests via CMake and CTest. Download the artifact only when successful, extract and run the EXE. **Validate Physics Roadmap (C++ Linux)** can be triggered manually from Actions; it validates a Linux build but is not yet a distributable bundle. Android is planned, not compiled yet.

## Local development (optional)
Requires Qt 6.4+ Widgets and a C++17 toolchain:
```
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
```
## Data and privacy
Curriculum is embedded as a Qt resource. All user data is local in `QStandardPaths::AppDataLocation/progress.json`; writes use QSaveFile. Import/export use the version-1 Physics Roadmap backup envelope. Export from the older app before switching, then import in Settings. Automatic saving is blocked if existing data is invalid, and restoration preserves a recovery copy. Avoid running multiple instances concurrently; multi-instance synchronization is not implemented. No analytics, account or network dependency. Links in About are optional.

## Distribution
Development builds are unsigned. Changing languages does not guarantee compatibility with Windows Smart App Control. Public GitHub Releases, Linux packaging and Android APK are future milestones. See `docs/THIRD-PARTY.md` before public distribution.
