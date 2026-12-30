import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Peran pengguna PijatKita.
///
/// Desain awal punya 3 kartu (Pemesan, Terapis, Pengelola). Sesuai permintaan,
/// pilihan disederhanakan menjadi 2: Pelanggan dan Mitra (mitra mencakup
/// terapis netra sekaligus pengelola organisasi).
enum AppRole {
  pelanggan(
    id: 'pelanggan',
    title: 'Saya Pelanggan',
    shortLabel: 'Pelanggan',
    tag: 'Layanan Pijat',
    description:
        'Pesan layanan pijat profesional ke lokasi Anda dengan terapis netra '
        'terpercaya dan tersertifikasi.',
    tagBg: PkColors.mintSoft2,
    tagInk: PkColors.mintInk,
    tileBg: PkColors.mintSoft,
    tileInk: PkColors.tealDeep,
    icon: Icons.spa_rounded,
    fieldNoun: 'pelanggan',
    welcomeTitle: 'Halo, selamat datang!',
    welcomeBody:
        'Saatnya bersantai. Cari terapis netra terdekat dan pesan layanan '
        'pijat langsung ke rumah atau kantor Anda.',
  ),
  mitra(
    id: 'mitra',
    title: 'Saya Mitra',
    shortLabel: 'Mitra',
    tag: 'Terapis & Pengelola',
    description:
        'Untuk terapis netra dan pengelola organisasi: kelola jadwal, terima '
        'pesanan dengan panduan audio, dan pantau penghasilan.',
    tagBg: PkColors.indigoSoft2,
    tagInk: PkColors.indigoInk,
    tileBg: PkColors.indigoSoft,
    tileInk: PkColors.indigo,
    icon: Icons.volunteer_activism_rounded,
    fieldNoun: 'mitra',
    welcomeTitle: 'Halo, mitra hebat!',
    welcomeBody:
        'Jadwal, pesanan masuk, dan penghasilan harian Anda semuanya ada di '
        'satu tempat — lengkap dengan panduan audio.',
  );

  const AppRole({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.tag,
    required this.description,
    required this.tagBg,
    required this.tagInk,
    required this.tileBg,
    required this.tileInk,
    required this.icon,
    required this.fieldNoun,
    required this.welcomeTitle,
    required this.welcomeBody,
  });

  final String id;
  final String title;
  final String shortLabel;
  final String tag;
  final String description;
  final Color tagBg;
  final Color tagInk;
  final Color tileBg;
  final Color tileInk;
  final IconData icon;
  final String fieldNoun;
  final String welcomeTitle;
  final String welcomeBody;

  /// Mitra butuh data organisasi saat mendaftar.
  bool get needsOrganization => this == AppRole.mitra;
}
