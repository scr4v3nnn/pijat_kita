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
- **Daftar Akun** dibuat baru dan konsisten dengan layar Masuk.

## Struktur

```
lib/
  main.dart                 titik masuk
  app.dart                  MaterialApp + tema + clamping skala teks
  theme/                    app_colors.dart, app_theme.dart
  models/
    app_role.dart           enum AppRole (pelanggan, mitra)
    booking.dart            layanan, durasi, preferensi, pembayaran, draft, mock
  widgets/
    pk_logo.dart            logo vektor, ubin logo, wordmark
    pk_widgets.dart         PkChip, PkTopBar, PkPrimaryButton, PkSoftButton,
                            PkField, PkInfoPanel, PkCard, PkRolePill
    pk_flow.dart            PkFlowScaffold, PkBottomCta, PkStepHeader,
                            PkSelectTile, PkRadioDot, PkTagBadge
    pk_illustrations.dart   SpaRoomImage (ilustrasi) & PkMapCanvas (peta vektor)
    pk_bottom_nav.dart      navigasi bawah 4 tab
  screens/
    splash_screen.dart, role_select_screen.dart, login_screen.dart,
    register_screen.dart, home_placeholder_screen.dart (mitra)
    customer/
      beranda_screen.dart, pilih_layanan_screen.dart, pilih_durasi_screen.dart,
      pilih_lokasi_screen.dart, preferensi_terapis_screen.dart,
      jadwal_screen.dart, konfirmasi_screen.dart, pembayaran_screen.dart,
      lacak_screen.dart, ulasan_screen.dart
test/
  widget_test.dart          alur, validasi, wizard booking, ulasan (14 tes)
  icon_test.dart            renderer master app icon (golden)
  goldens/app_icon.png      1024×1024
```

## Menjalankan

```bash
flutter pub get
flutter run                # pilih device (web / android / linux)
flutter test               # 14 tes
flutter build web --release
# perbarui master app icon setelah mengubah logo:
flutter test --update-goldens test/icon_test.dart
```

## Catatan

- Belum ada backend: semua aksi memakai data contoh & jeda buatan (600–700 ms).
- Belum diimplementasikan: layar mitra/terapis `T02–T13` dan pengelola
  `P02–P14` dari file Figma — menyusul di iterasi berikutnya (peran Mitra masih
  mendarat di placeholder).
