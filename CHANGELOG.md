# Changelog

## [Unreleased]

Fondasi generik di-backport dari proyek turunan (UICare). Backend contoh tetap DummyJSON.

### Added
- Konfigurasi environment via `--dart-define-from-file=env/<flavor>.json` (default `https://dummyjson.com`) dan flavor Android `staging`/`production`, plus `.vscode/launch.json`.
- Failure terstruktur: `ApiFailure` (statusCode, code, error per field, Retry-After), `InvalidResponseFailure`, `NetworkFailure.isTimeout`.
- Komponen core: `AppLoading`, `AppDialog`, `MyButton`, `MyElevatedButton`, `AppHeaderBar`, `Skeleton`, `MyDotSeparator`, `Clipper`, `FilterBottomSheet`, `FilterStatusSelector`, `ImageCacheNetwork`, serta `BaseField` (text input, dropdown single/multi, filter dropdown, date range).
- Helper: `FormatDateHelper` (locale `id`), `AppPlatformHelper` (versi app, buka URL), `ShareHelper`; service `PermissionService`.
- `ColorConstant`, `ImageConstant`, folder `assets/images/`.
- Localization Material Indonesia (`flutter_localizations`), versi aplikasi di splash, avatar ber-cache di home.
- `AGENTS.md`, `proguard-rules.pro`, dan test untuk network, storage, logger, komponen, serta helper.

### Changed
- `AuthInterceptor`: refresh token DummyJSON single-flight, invalidasi sesi saat refresh gagal, 401 token lama di-retry tanpa refresh.
- `StorageService`: dapat diinjeksi, `saveSession` atomik, token tidak lagi disimpan di dalam profil.
- `SessionService`: navigasi tidak di-await, logout memakai `try/finally`, `handleUnauthorized`.
- `AppLogger` dan `DebugLogInterceptor`: redaksi penuh token, kredensial, dan data pribadi; header/body HTTP tidak dicatat.
- `ToastHelper` memakai `toastification` (menggantikan `fluttertoast`) dan menampilkan judul.
- Login memakai `TextInputField` + `MyButton` dengan toggle visibilitas password.
- Lint `prefer_relative_imports` dan `directives_ordering`.

### Fixed
- Manifest Android utama tidak memiliki izin `INTERNET`, sehingga build release tidak dapat mengakses jaringan.
- `removeWhere` pada header Dio yang case-insensitive merusak map dan menyebabkan `TypeError` saat header ditulis ulang.
- Dropdown `dropdown_search` 8.x gagal dirender ("No Material widget found") karena memakai widget `material_ui`.
