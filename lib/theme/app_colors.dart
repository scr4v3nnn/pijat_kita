import 'package:flutter/material.dart';

/// Design tokens PijatKita.
///
/// Palet diambil dari file desain (Figma): latar lavender lembut, teks navy,
/// aksen teal/emerald, plus warna peran (mint untuk Pelanggan, indigo untuk
/// Mitra).
class PkColors {
  PkColors._();

  // ---- Latar & permukaan -------------------------------------------------
  static const Color bg = Color(0xFFF7F7FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEEF2F8);
  static const Color hairline = Color(0xFFEEF1F8);

  // ---- Teks --------------------------------------------------------------
  static const Color ink = Color(0xFF0F172A);
  static const Color inkTitle = Color(0xFF1A2137);
  static const Color inkSoft = Color(0xFF475569);
  static const Color inkBody = Color(0xFF2E3440);
  static const Color muted = Color(0xFF64748B);
  static const Color faint = Color(0xFF94A3B8);

  // ---- Aksen utama (teal) ------------------------------------------------
  static const Color teal = Color(0xFF006C62);
  static const Color tealDeep = Color(0xFF0D5C53);
  static const Color tealBright = Color(0xFF0D9B8A);
  static const Color tealGlow = Color(0xFF2BB8A8);
  static const Color mint = Color(0xFF5ED8C8);
  static const Color mintSoft = Color(0xFFE4F3EF);
  static const Color mintSoft2 = Color(0xFFD8F4EE);
  static const Color mintInk = Color(0xFF0A6F5B);

  // ---- Navy / tombol gelap ------------------------------------------------
  static const Color navy = Color(0xFF1C263B);
  static const Color navyButton = Color(0xFF303B50);

  // ---- Peran Mitra (indigo) ----------------------------------------------
  static const Color indigo = Color(0xFF4655C4);
  static const Color indigoInk = Color(0xFF3C4DB8);
  static const Color indigoSoft = Color(0xFFE6E8FA);
  static const Color indigoSoft2 = Color(0xFFE1E6FC);

  // ---- Aksesibilitas / panel info ----------------------------------------
  static const Color infoPanel = Color(0xFFEEF2F8);
  static const Color infoCircle = Color(0xFFDDE8F5);
  static const Color biometricBg = Color(0xFFE9EFFB);
  static const Color periwinkle = Color(0xFFE9ECFA);
  static const Color periwinkleInk = Color(0xFF394257);
  static const Color radioIdle = Color(0xFFDEE3FA);

  // ---- Gelap (splash) ----------------------------------------------------
  static const Color dark = Color(0xFF0B121F);
  static const Color darkNode = Color(0xFF1E293B);
  static const Color darkNodeText = Color(0xFFE2E8F0);
  static const Color darkMuted = Color(0xFF94A3B8);
  static const Color darkTealGlow = Color(0xFF0D3B42);
  static const Color darkAmberGlow = Color(0xFF3A2A1F);

  // ---- Status ------------------------------------------------------------
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerSoft = Color(0xFFFDECEA);

  // ---- Layar terapis / mitra (T02–T11) ------------------------------------
  static const Color peachSoft = Color(0xFFFFE2C0);
  static const Color peachSoft2 = Color(0xFFFCE1C4);
  static const Color peachInk = Color(0xFF8A4B18);
  static const Color amberTile = Color(0xFFFEF4D8);
  static const Color amberInk = Color(0xFFA15C14);
  static const Color lavenderPanel = Color(0xFFEEF0FC);
  static const Color mintPill = Color(0xFFCBF4E4);
  static const Color mintPillInk = Color(0xFF096E60);
  static const Color greenOk = Color(0xFF0A7A3C);
  static const Color greenOkSoft = Color(0xFFDDF7E6);
  static const Color rejectRed = Color(0xFFC81E1E);
  static const Color navyBar = Color(0xFF1F2937);
  static const Color orangeCore = Color(0xFFFFA700);
  static const Color orangeRing = Color(0xFFF8D6A2);
  static const Color orangeHalo = Color(0xFFFCE9CD);
  static const Color textOnDark = Color(0xFFC7D0DF);
}
