# SinyalCare 360 Flutter — Bug-Fix Plan

## Goal
Perbaiki bug/anomali yang ditemukan saat audit project Flutter ini, dengan tetap mempertahankan arsitektur dan dependency yang ada.

## Baseline
- `flutter analyze`: 1 info (`unnecessary_import` di `lib/main.dart`)
- `flutter test`: 1 test lulus
- `flutter build web`: berhasil compile, hanya warning wasm dari dependency

## Issues Found & Fixes

### Issue 1 — Unnecessary import in `lib/main.dart`
- **File:** `lib/main.dart`
- **Problem:** `import 'package:flutter/foundation.dart';` tidak perlu karena `flutter/material.dart` sudah mengekspor `debugPrint`.
- **Fix:** Hapus baris import tersebut.
- **Complexity:** simple
- **Verify:** `flutter analyze` exit 0 tanpa unnecessary_import.

### Issue 2 — Monthly reward counter resets on every login
- **File:** `lib/providers/app_provider.dart`
- **Problem:** `_monthYearKey` tidak di-reset di `logout()`, sehingga setiap kali user logout lalu login ulang, `_ensureMonthKey()` selalu mendeteksi perubahan key dan mengenolkan `_monthEarnedMb` meski masih di bulan yang sama.
- **Fix:** Di dalam `logout()`, set `_monthYearKey = 0` (bersama variabel state lainnya).
- **Complexity:** simple
- **Verify:** Unit test: set `_monthYearKey` ke bulan lalu, panggil `logout()`, lalu panggil `verifyOtp()` — `_monthEarnedMb` harus tetap 0 (karena bulan baru) atau dipertahankan jika masih bulan yang sama? Karena `logout()` reset ke 0, `verifyOtp` akan menginisialisasi ulang dari key saat ini. Test yang konkret: set state `_monthYearKey = 202401` dan `_monthEarnedMb = 100`, panggil `logout()`, pastikan `_monthYearKey == 0` dan `_monthEarnedMb == 0`.

### Issue 3 — `runNetworkScan` can run while unauthenticated
- **File:** `lib/providers/app_provider.dart`
- **Problem:** `runNetworkScan()` tidak memeriksa `_isAuthenticated`, sehingga tombol manual scan di HomeScreen bisa dipicu sebelum login (meski UI menyembunyikannya, pemanggilan langsung tetap mungkin).
- **Fix:** Guard awal method: `if (!_isAuthenticated) return;`.
- **Complexity:** simple
- **Verify:** Unit test: buat provider, panggil `runNetworkScan('manual_speedtest')` tanpa login, pastikan `_analyticsSamples` kosong dan `_rewardWallet` tidak berubah.

### Issue 4 — HomeScreen always shows static mock network health
- **Files:** `lib/providers/app_provider.dart`, `lib/screens/home_screen.dart`
- **Problem:** HomeScreen selalu membaca `mockNetworkHealth` statis, padahal aplikasi sudah mengumpulkan `AnalyticsSample`. User tidak melihat data jaringan hasil scan terbaru.
- **Fix:** 
  1. Tambahkan getter `latestNetworkHealth` di `AppProvider` yang membangun `NetworkHealth` dari `analyticsSamples.first` jika ada; jika tidak, fallback ke `mockNetworkHealth`.
  2. Gunakan `provider.latestNetworkHealth` di `HomeScreen` sebagai pengganti `mockNetworkHealth`.
  3. Pastikan signal bars, latency, bandwidth, dan overall health berasal dari sample terbaru.
- **Complexity:** complex (perlu mapping model dan state-dependent UI)
- **Verify:** Widget test: inject provider dengan satu `AnalyticsSample`, panggil `tester.pumpWidget(...)`, pastikan nilai RSRP/latency/download yang ditampilkan cocok dengan sample, bukan mock.

### Issue 5 — SignalDiagnosticScreen result is local only
- **Files:** `lib/screens/signal_diagnostic_screen.dart`, `lib/providers/app_provider.dart`
- **Problem:** Setelah menjalankan diagnostic, hasil hanya disimpan di state lokal `_result`; tidak masuk ke analytics history dan tidak memberi reward.
- **Fix:** Di `_runDiagnostic()` setelah setState `_result`, panggil `context.read<AppProvider>().runNetworkScan('diagnostic')`. Jika hasil diagnostic menunjukkan sinyal buruk (misal rsrp < -95 atau latency > 120), panggil `maybeCreateSignalTicket(...)`.
- **Complexity:** simple (satu pemanggilan ke provider)
- **Verify:** Widget test: jalankan diagnostic, pastikan `provider.analyticsSamples.length` bertambah 1 dan reward wallet bertambah (jika belum cap).

### Issue 6 — Auto-ticket generation never triggered
- **File:** `lib/providers/app_provider.dart`
- **Problem:** `maybeCreateSignalTicket` dan `maybeCreateOutageTicket` ada tapi tidak pernah dipanggil, sehingga fitur tiket otomatis tidak berfungsi.
- **Fix:** Di `_runAutoScan()`, setelah membuat sample, panggil:
  - `maybeCreateSignalTicket(rsrp: sample.network.rsrp, latency: sample.network.latencyMs);`
  - Iterasi `_areaIssues` untuk mencari yang statusnya aktif dan berada dalam radius user; jika cocok, panggil `maybeCreateOutageTicket(issue)`.
- **Complexity:** complex (logika geospatial sederhana + state update)
- **Verify:** Unit test: atur `_areaIssues` dengan issue di Jakarta Selatan, panggil `_runAutoScan()` dengan sample di koordinat yang sama, pastikan tiket otomatis dibuat.

### Issue 7 — Quick actions grid comment/code mismatch
- **File:** `lib/screens/home_screen.dart`
- **Problem:** Komentar bilang "2-col zig-zag" tetapi `crossAxisCount: 3`. UI tetap berfungsi tapi menyesatkan.
- **Fix:** Update komentar menjadi "3-column compact grid" agar sesuai implementasi, atau ubah ke 2 kolom sesuai komentar. **Decision:** ubah komentar (lebih aman, tidak mengubah layout yang sudah valid).
- **Complexity:** simple
- **Verify:** `flutter analyze` bersih dan build berhasil.

## Implementation Order
1. Issue 1, 2, 3, 7 (simple, pada file terpisah tapi semua bisa dikerjakan bersama)
2. Issue 4 (depends on provider mapping)
3. Issue 5 (depends on provider)
4. Issue 6 (depends on Issue 5 logic)

## Acceptance Criteria
- [ ] `flutter analyze` exit 0 tanpa issue.
- [ ] `flutter test` lulus (dengan test tambahan untuk Issue 2, 3, 4, 5, 6).
- [ ] `flutter build web` tetap berhasil.
- [ ] HomeScreen menampilkan data jaringan dari sample terbaru.
- [ ] Diagnostic memberi reward dan menyimpan sample.
- [ ] Auto-ticket terpicu saat kondisi sinyal buruk atau user berada di area outage.
