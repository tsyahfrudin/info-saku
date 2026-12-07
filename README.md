# InfoSaku

Aplikasi pencatatan keuangan pribadi yang **offline-first** untuk Android. InfoSaku membantu kamu mencatat pemasukan, pengeluaran, transfer antar akun, serta tagihan berulang — seluruh data tersimpan lokal di perangkat, tanpa perlu koneksi internet.

![Flutter](https://img.shields.io/badge/Flutter-3.13+-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Database](https://img.shields.io/badge/Database-SQLite%20%2B%20Drift-003B57?logo=sqlite&logoColor=white)
![State](https://img.shields.io/badge/State-Riverpod-42A5F5)
![License](https://img.shields.io/badge/License-MIT-green)

---

## Fitur

| Modul | Deskripsi |
|-------|-----------|
| 📊 **Dashboard** | Ringkasan saldo total, pemasukan/pengeluaran periode, dan distribusi transaksi per kategori. |
| 🏦 **Akun** | Kelola banyak akun (tunai, bank, e-wallet) dengan saldo awal masing-masing. |
| 💸 **Transaksi** | Pencatatan pemasukan, pengeluaran, dan saldo awal lengkap dengan kategori dan catatan. |
| 🔁 **Transfer** | Perpindahan dana antar akun yang tidak dihitung sebagai pengeluaran. |
| 🏷️ **Kategori** | Kategorisasi transaksi dengan ikon dan warna yang dapat disesuaikan. |
| 📅 **Tagihan** | Kelola tagihan/utang berulang beserta status pembayaran dan ringkasannya. |
| 🔔 **Notifikasi** | Pengingat jadwal tagihan menggunakan notifikasi lokal. |
| 💾 **Backup & Restore** | Ekspor dan impor seluruh data dalam format JSON melalui file picker / share. |

---

## Arsitektur

InfoSaku menerapkan **feature-modular architecture** dengan pemisahan layer yang tegas:

```
Presentation (Flutter Widgets + Riverpod)
        ↓
Domain (Entities, Repositories, Use Cases)
        ↓
Data (Repository Implementations, DAOs)
        ↓
SQLite + Drift
```

**Aturan bisnis utama:**

- Saldo **tidak disimpan** sebagai kolom, melainkan dihitung dari transaksi:
  `INITIAL_BALANCE + INCOME - EXPENSE + TRANSFER_IN - TRANSFER_OUT`.
- Saldo awal direpresentasikan sebagai transaksi bertipe `INITIAL_BALANCE`.
- Transfer dicatat sebagai perpindahan dana antar akun, **bukan** pengeluaran.
- Tidak ada query database langsung dari layer UI — semua akses melalui Repository.

### Struktur Direktori

```
lib/
├── core/
│   ├── backup/          # Layanan backup & restore JSON
│   ├── database/        # Tabel Drift, DAO, migration, provider
│   ├── notification/    # Penjadwalan notifikasi lokal
│   ├── router/          # Konfigurasi go_router
│   ├── theme/           # Tema & styling aplikasi
│   └── utils/           # Helper & formatter
├── features/
│   ├── accounts/        # Modul akun
│   ├── categories/      # Modul kategori
│   ├── dashboard/       # Modul dashboard
│   ├── home/            # Shell navigasi utama
│   ├── obligations/     # Modul tagihan & pengingat
│   ├── settings/        # Pengaturan & backup/restore
│   ├── transactions/    # Modul transaksi
│   └── transfers/       # Modul transfer
└── shared/              # Widget & komponen reusable
```

---

## Tech Stack

| Kategori | Teknologi |
|----------|-----------|
| Framework | Flutter |
| State Management | `flutter_riverpod` |
| Routing | `go_router` |
| Database | `drift`, `drift_flutter`, `sqlite3_flutter_libs` |
| Notifikasi | `flutter_local_notifications`, `timezone` |
| Backup | `file_picker`, `share_plus`, `path_provider` |
| Utilitas | `intl`, `uuid` |

---

## Memulai

### Prasyarat

- Flutter SDK (stable) dengan Dart `^3.13.2`
- Android SDK & perangkat/emulator Android

### Instalasi

```bash
git clone https://github.com/tsyahfrudin/info-saku.git
cd info-saku
flutter pub get
```

### Generate kode Drift

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Menjalankan aplikasi

```bash
flutter run
```

### Build APK

```bash
flutter build apk --release
```

---

## Pengujian & Kualitas Kode

```bash
flutter analyze
flutter test
```

Proyek ini memiliki cakupan pengujian untuk layer database, repository, use case, layanan backup, penjadwalan notifikasi, serta widget test untuk halaman transaksi dan dashboard.

---

## Status Proyek

Seluruh fase pengembangan MVP telah selesai:

| Phase | Modul | Status |
|-------|-------|--------|
| 0 | Project Foundation | ✅ Selesai |
| 1 | Database Layer | ✅ Selesai |
| 2 | Account | ✅ Selesai |
| 3 | Category | ✅ Selesai |
| 4 | Transaction | ✅ Selesai |
| 5 | Transfer | ✅ Selesai |
| 6 | Dashboard | ✅ Selesai |
| 7 | Obligation | ✅ Selesai |
| 8 | Notification | ✅ Selesai |
| 9 | Backup & Restore | ✅ Selesai |
| 10 | UI Polish | ✅ Selesai |
| 11 | Testing | ✅ Selesai |

---

## Lisensi

Dirilis di bawah [MIT License](LICENSE).

```
Copyright (c) 2026 tsyahfrudin
```

**Sumber & atribusi:** InfoSaku dikembangkan oleh [tsyahfrudin](https://github.com/tsyahfrudin) dan tersedia secara open source di [github.com/tsyahfrudin/info-saku](https://github.com/tsyahfrudin/info-saku). Jika kamu menggunakan, memodifikasi, atau mendistribusikan ulang proyek ini, harap tetap mencantumkan atribusi kepada penulis asli beserta tautan repositori sumber sesuai ketentuan lisensi MIT.
