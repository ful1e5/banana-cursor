# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [unreleased]

### Added

-   Cursor sizes up to `256px` (X11 adds 128/160/192/256, Windows adds the 256 tier) for HiDPI displays
-   `Dockerfile` for a reproducible, pinned-toolchain build (`docker build --output type=local,dest=./bin .`)

### Fixed

-   `build.sh` now waits for all parallel jobs and fails fast instead of allowing partial archives; dead `get_config_file` helper removed
-   Windows Large tier corrected from `78` to `77` (`96 × 4/5 = 76.8 → 77`), matching the documented size table
-   README install/build instructions (archive names, wrong Windows example config, Docker quick-start)

### Issue Fixes

-   Fix #3

## [v2.0.0] - 24 July 2024

### :warning: Changes for Developers/Package Distributors

-   The 'bitmaps' directory has been removed from the git repository. You can now generate the PNG files using `yarn render` or download them from the release assets.

-   The `build.toml` file has been removed. Instead, the cursor build configurations are now distributed according to platforms within the `configs` directory:
    -   `configs/x.build.toml`: Used to build XCursor.
    -   `configs/win_rg.build.toml`: Used to build regular size Windows cursors.
    -   `configs/win_lg.build.toml`: Used to build large size Windows cursors.
    -   `configs/win_xxl.build.toml`: Used to build extra large size Windows cursors.

### What's New?

-   Banana cursor is now customizable 🎊
-   Banana Green 🎊
-   Banana Blue 🎊
-   Banana Red 🎊
-   Support `256px` cursors
-   Official Distributing `16` and `20` XCursors
-   Multi Resolution Windows Cursors
-   Attach version meta-data inside cursor packages
-   Using [cbmp v1.1.1](https://github.com/ful1e5/cbmp/tree/v1.1.1) for rendering cursor bitmaps.

### Changes

-   build script renamed (`release.sh` -> `build.sh`)
-   Use 'xz' for better compression in `build.sh` script
-   De-framed animated cursors to static SVG files

## [v1.0.0] - 02 November 2022

### Added

-   CI/CD Pipelines
-   Logo and badges
-   Initial release 🎊

[unreleased]: https://github.com/ful1e5/banana-cursor/compare/v2.0.0...main
[v2.0.0]: https://github.com/ful1e5/banana-cursor/compare/v2.0.0...v1.0.0
[v1.0.0]: https://github.com/ful1e5/banana-cursor/tree/v1.0.0
