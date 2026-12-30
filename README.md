# PijatKita

Aplikasi mobile (Flutter) untuk layanan pijat profesional disabilitas netra —
ramah screen reader, dengan badge WCAG 2.1 AAA di splash.

Dibangun dari desain Figma "Untitled". Isi iterasi sekarang:

## Alur onboarding + autentikasi

1. **01 — Splash**: badge aksesibilitas, logo baru, pil fitur, CTA `Mulai`.
2. **02 — Pilih Peran**: 2 peran — **Pelanggan** (teal) dan **Mitra** (indigo,
   mencakup terapis netra & pengelola organisasi).
3. **03 — Masuk Akun**: login nomor HP `+62` + kata sandi, OTP suara, tombol
   biometrik.
4. **03b — Daftar Akun**: nama, nomor HP, organisasi (khusus mitra), kata sandi
   + konfirmasi, persetujuan S&K, CTA menempel di bawah.

## Alur pelanggan (booking → bayar → lacak → ulasan)

Login sebagai **Pelanggan** membuka Beranda dengan 4 tab
(Beranda · Pesanan · Riwayat · Profil). Dari `Pesan Sekarang`:

| # | Layar | Isi |
|---|-------|-----|
| 04 | **Beranda** | sapaan + badge terverifikasi, kartu lokasi, kartu inklusif, kartu layanan dengan ilustrasi ruang spa (vektor), CTA, nav bawah |
| 05 | **Pilih Layanan** | langkah 1/5 · 4 layanan (Relaksasi/POPULER, Refleksi, Pegal Linu, Ibu & Bayi/KHUSUS) |
| 06 | **Pilih Durasi** | langkah 2/5 · 60/90/120 menit + harga, "Termasuk minyak aromaterapi", baris **Bantuan Suara & Narasi** + `Baca Pilihan` |
| 07 | **Lokasi Layanan** | langkah 3/5 · peta vektor + ripple GPS, kartu alamat + patokan, kartu pendamping resmi |
| 08 | **Pilih Terapis** | langkah 4/5 · Laki-laki / Perempuan / Tanpa Preferensi (CEPAT) + kartu jaminan |
| 09 | **Jadwal** | langkah 5/5 · Sekarang vs Jadwalkan Nanti, panel tanggal & jam (nonaktif saat "Sekarang", aktif saat "Jadwalkan Nanti") |
| 10 | **Konfirmasi Pesanan** | ringkasan layanan/jadwal/alamat/mitra + rincian biaya (transport GRATIS) |
| 12 | **Pembayaran** | total tagihan, 3 metode (E-Wallet/VA/Tunai), catatan bagi hasil |
| 11 | **Lacak Pesanan** | peta + rute putus-putus, ETA/GPS/tujuan, status, kartu terapis + pendamping + plat, PIN tiba |
| 13 | **Ulasan** | kartu terapis, 5 bintang interaktif + label suasana, chip "hal yang disukai", catatan 140 karakter, `Lewati Ulasan` |

Setelah ulasan terkirim, pengguna kembali ke Beranda dengan snackbar terima
kasih. Data pesanan mengalir lewat satu objek `BookingDraft` (layanan → durasi →
lokasi → terapis → jadwal → pembayaran), jadi ringkasan di layar Konfirmasi dan
nominal di Pembayaran selalu ikut pilihan pengguna.

**Penyimpanan lokal (modul pelanggan)**: profil, alamat tersimpan, pesanan
aktif, riwayat, ulasan, notifikasi, dan preferensi aksesibilitas dibaca/ditulis
lewat `CustomerStore` (`lib/data/customer_store.dart`) di atas
`CustomerDatabaseBackend` — SQLite (`sqflite`) di Android/iOS, berkas JSON di
desktop, dan memori di web/test. Karena itu tab **Pesanan**, **Riwayat**, dan
**Profil** di Beranda sudah berfungsi penuh.

## Alur mitra / terapis (T02–T11)

Login sebagai **Mitra** membuka `TherapistShell` dengan 5 tab
(**Pijat · Pesanan · Jadwal · Saldo · Akun**), state tiap tab dijaga
`IndexedStack`.

| # | Layar | Isi |
|---|-------|-----|
| T02 | **Beranda Terapis** | sakelar besar `Siap Menerima Pesanan` (Aktif/Nonaktif), panel suara & getar, `Sensor Sentuh Penuh` + `Standar Aksesibilitas`, kartu pendamping siaga |
| T03 | **Pesanan Masuk** | countdown 30 detik asli (auto-tolak saat habis), rincian layanan/durasi/jarak, `TERIMA (Ketuk 2x)` + `TOLAK PESANAN` |
| T04 | **Konfirmasi Suara** | eyes-free: 3 metode respon (Pengumuman Suara / Nada Khusus / Getar Berulang), status mikrofon, tombol suara `Ucapkan "Terima"` |
| T05 | **Pesanan Diterima** | detail pemesan (nama, alamat, jam mulai), banner pendamping, CTA gelap `Panggil Pendamping` |
| T06 | **Panggil Pendamping** | tombol oranye besar `PANGGIL PENDAMPING` (ketuk dua kali), kartu Mas Hendra + ETA, bar `Panggilan Langsung` |
| T07 | **Navigasi Audio** | status penjemputan, kartu petugas/ETA/telepon, banner getar, `Telepon Pendamping` |
| T08 | **Tiba di Lokasi** | pelanggan + kamar, paket sesi, konfirmasi pendamping, `Saya Sudah Tiba` & `Mulai Layanan` |
| T09 | **Layanan Berlangsung** | timer `52:30` dari 90 menit, bar progres, `Ucapkan Sisa Waktu`, pengingat menit 80 & 90, `Selesaikan Layanan` |
| T10 | **Jadwal Terapis** | chip tanggal + `Total 3 Sesi`, banner suara, 3 kartu sesi (`Segera Tiba` / `Terkonfirmasi`) |
| T11 | **Dompet Pendapatan** | ringkasan audio, `Total Saldo Hari Ini` Rp 350.000, rincian bagi hasil 80/20 |

Alurnya tersambung penuh: tab **Pesanan** → `Simulasikan Panggilan Masuk` →
T03 → T04 → T05 → T06 → T07 → T08 → T09 → balik ke Beranda shell dengan
snackbar saldo (80% × Rp180.000 = Rp144.000, konsisten dengan total di alur
pelanggan).

## Yang di-improve dari desain

- **Logo baru** (`lib/widgets/pk_logo.dart`): teratai 3 kelopak yang ditadah
  lengkung telapak tangan + kilau, digambar vektor (`CustomPainter`) sehingga
  tajam di semua ukuran; wordmark `Pijat` putih + `Kita` mint.
- **App icon** diturunkan dari logo (`test/goldens/app_icon.png` → mipmap
  Android + ikon web/PWA). **Font** Plus Jakarta Sans di-bundle (5 bobot).
- **Penomoran langkah disatukan**: desain aslinya campur (1–3 dari 3 lalu 2 dari
  4); sekarang satu wizard **5 langkah** dengan bar progres bersegmen.
- **Panel jadwal**: di desain tetap terlihat "terpilih" walau mode "Sekarang"
  aktif; sekarang panel di-dim + di-disable sampai pengguna memilih
  `Jadwalkan Nanti`, lengkap dengan petunjuk.
- **Konsistensi harga & ringkasan**: desain menulis "60 Menit / Rp140.000" di
  layar Pembayaran padahal durasi terpilih 90 menit; sekarang semua angka,
  layanan, jadwal, dan preferensi diambil dari `BookingDraft`.
- **Ilustrasi & peta digambar vektor** (tidak butuh aset foto/API peta):
  `SpaRoomImage`, `PkMapCanvas(route: …)`.
- **Aksesibilitas**: label `Semantics` pada tombol/kartu/field/stepper, target
  sentuh ≥ 48 dp, skala teks sistem dibatasi 0.9–1.35×, ucapan status lewat
  SnackBar.
- **Tombol `PANGGIL PENDAMPING` (T06)**: pengguna biasa harus ketuk dua kali,
  tapi `Semantics.onTap` memanggil pendamping langsung supaya pengguna screen
  reader (yang aktivasinya memang ketuk dua kali) tidak mentok di petunjuk.
- **Selesai layanan / ulasan** memakai route shell bernama (`'shell'` +
  `popUntil`) supaya kembali ke Beranda, bukan ke Splash.
- **Daftar Akun** dibuat baru dan konsisten dengan layar Masuk.

## Struktur

```
lib/
  main.dart                 titik masuk
  app.dart                  MaterialApp + tema + clamping skala teks
  theme/                    app_colors.dart, app_theme.dart
  data/
    customer_database.dart  kontrak penyimpanan lokal (io/web/test)
    customer_store.dart     state reaktif modul pelanggan
  models/
    app_role.dart           enum AppRole (pelanggan, mitra)
    customer_models.dart    akun, alamat, pesanan, ulasan, notifikasi
    booking.dart            layanan, durasi, preferensi, pembayaran, draft, mock
    therapist.dart          IncomingOrder, CompanionInfo, ScheduleSession,
                            EarningsSummary (+ mock)
  widgets/
    pk_logo.dart            logo vektor, ubin logo, wordmark
    pk_widgets.dart         PkChip, PkTopBar, PkPrimaryButton, PkSoftButton,
                            PkField, PkInfoPanel, PkCard, PkRolePill
    pk_flow.dart            PkFlowScaffold, PkBottomCta, PkStepHeader,
                            PkSelectTile, PkRadioDot, PkTagBadge
    pk_illustrations.dart   SpaRoomImage (ilustrasi) & PkMapCanvas (peta vektor)
    pk_bottom_nav.dart      navigasi bawah (4 tab pelanggan / 5 tab mitra)
  screens/
    splash_screen.dart, role_select_screen.dart, login_screen.dart,
    register_screen.dart
    customer/
      beranda_screen.dart, pilih_layanan_screen.dart, pilih_durasi_screen.dart,
      pilih_lokasi_screen.dart, preferensi_terapis_screen.dart,
      jadwal_screen.dart, konfirmasi_screen.dart, pembayaran_screen.dart,
      lacak_screen.dart, ulasan_screen.dart
    therapist/
      therapist_shell.dart, t_home_tab.dart, t_jadwal_tab.dart,
      t_pendapatan_tab.dart, t_pesanan_masuk_screen.dart,
      t_konfirmasi_suara_screen.dart, t_pesanan_diterima_screen.dart,
      t_panggil_pendamping_screen.dart, t_status_penjemputan_screen.dart,
      t_tiba_di_lokasi_screen.dart, t_layanan_berlangsung_screen.dart
test/
  widget_test.dart          onboarding, wizard booking, ulasan, alur mitra (21 tes)
  customer_database_test.dart  database lokal & CustomerStore (7 tes)
  icon_test.dart            renderer master app icon (golden)
  goldens/app_icon.png      1024×1024
```

## Menjalankan

```bash
flutter pub get
flutter run                # pilih device (web / android / linux)
flutter test               # 28 tes
flutter build web --release
# perbarui master app icon setelah mengubah logo:
flutter test --update-goldens test/icon_test.dart
```

## Kolaborasi (2 orang)

Repo ini dipakai berdua, jadi alurnya:

```bash
git clone https://github.com/scr4v3nnn/pijat_kita.git
git checkout -b feat/nama-fitur        # kerja di branch sendiri, jangan di main
# ...ngoding...
flutter analyze && flutter test        # pastikan bersih sebelum commit
git add -A && git commit -m "feat: ..."
git pull --rebase origin main          # tarik perubahan teman dulu
git push -u origin feat/nama-fitur     # lalu buka Pull Request di GitHub
```

- Yang punya repo mengundang teman lewat **Settings → Collaborators → Add
  people** (repo privat pun bisa).
- Jangan `git push --force` ke `main`. Kalau push ditolak, jalankan
  `git pull --rebase origin main` lalu push lagi.
- Setelah `git pull`, selalu `flutter pub get` (kalau `pubspec.yaml` berubah).
- Jangan commit `build/`, `.dart_tool/`, atau `.idea/` (sudah ada di
  `.gitignore`); `pubspec.lock` justru **di-commit** biar versi paket sama.

## Catatan

- Belum ada backend jaringan: data contoh + jeda buatan (600–700 ms); modul
  pelanggan menyimpan state ke database lokal (`CustomerStore`).
- Belum diimplementasikan: layar pengelola/organisasi `P02–P14` dari file Figma.
- Seri terapis `T02–T11` sudah jalan penuh lewat peran **Mitra**.
- Tangkapan layar hasil verifikasi (headless Brave 390×844) tidak masuk repo.
