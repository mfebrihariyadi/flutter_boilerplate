# Panduan Agen AI

Panduan ini berlaku untuk seluruh repositori Flutter Boilerplate.

## Sebelum Bekerja

- Baca `README.md` dan `OVERVIEW.md` terlebih dahulu, lalu periksa kode terkait tugas.
- Periksa perubahan yang sudah ada di working tree. Jangan menimpa atau membatalkan perubahan pengguna di luar lingkup tugas.
- Jika dokumentasi berbeda dengan kode, laporkan perbedaannya; jangan diam-diam menyamakan salah satunya.

## Backend Contoh

- Backend contoh boilerplate adalah **DummyJSON** (`https://dummyjson.com`) dan harus tetap demikian.
- Pertahankan alur `POST /auth/login`, `GET /auth/me`, dan `POST /auth/refresh` beserta dukungan access + refresh token (`AuthConfig`).
- Jangan memasukkan endpoint atau kontrak API proyek turunan ke boilerplate. Proyek turunan mengganti `baseUrl` lewat `env/<flavor>.json`.

## Pola Kode

- Pertahankan pemisahan layer: API dan pemetaan JSON di `lib/app/data/`, entity, kontrak, dan use case di `lib/app/domain/`, presentasi per fitur di `lib/app/modules/`, fasilitas bersama di `lib/core/`.
- Gunakan import relatif (`prefer_relative_imports`) dan urutan directive sesuai lint.
- Repository mengembalikan `Either<Failure, T>`; gunakan `ApiFailure`, `NetworkFailure`, dan `InvalidResponseFailure` alih-alih melempar exception ke UI.
- Ikuti pola GetX: view hanya rendering, state dan aksi dikendalikan controller. Jangan `await` `Get.offAllNamed`/`Get.toNamed` untuk redirect.
- Gunakan komponen dan helper di `lib/core/` (`MyButton`, `TextInputField`, `BaseField`, `AppDialog`, `AppLoading`, `ToastHelper`, `FormatDateHelper`, dst.) sebelum membuat yang baru. Komponen khusus fitur ditempatkan di `lib/app/modules/<modul>/components/`.
- Komponen dropdown memakai `dropdown_search` yang bergantung pada `material_ui`; pastikan `BaseDropdownField.localizationsDelegates` terdaftar di aplikasi dan host test.
- Jangan menambah, mengganti, atau menaikkan versi dependency maupun SDK tanpa persetujuan pengguna.

## Keamanan

- Jangan menyimpan kredensial, token, atau data pribadi nyata di source code, dokumentasi, fixture, maupun log. Gunakan data sintetis.
- Logging wajib melalui `AppLogger`, yang me-redact token, kredensial, dan data pribadi. Jangan mencatat header Authorization, body request, atau objek arbitrer.
- Jangan melakukan commit `env/*.json`, keystore, atau `key.properties`.

## Pemeriksaan

Gunakan Flutter sesuai `.fvmrc` (utamakan FVM). Untuk perubahan Dart, jalankan dari root proyek:

```powershell
fvm dart format <path-yang-diubah>
fvm flutter analyze
fvm flutter test
```

Tambahkan atau sesuaikan test ketika perilaku berubah. Laporkan pemeriksaan yang tidak dapat dijalankan.
