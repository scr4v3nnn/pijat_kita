import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_illustrations.dart';
import '../../widgets/pk_widgets.dart';
import 'ulasan_screen.dart';

/// 11 — Lacak pesanan (terapis dalam perjalanan).
class LacakScreen extends StatelessWidget {
  const LacakScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final TherapistInfo t = mockTherapist;

    return PkFlowScaffold(
      title: 'Lacak Pesanan',
      trailing: PkRoundIconButton(
        icon: Icons.headset_mic_rounded,
        iconColor: PkColors.teal,
        semanticLabel: 'Hubungi pusat layanan',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Menghubungi pusat layanan…')),
        ),
      ),
      footer: PkBottomCta(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PkPrimaryButton(
              label: 'Beri Ulasan Terapis',
              icon: Icons.arrow_forward_rounded,
              background: PkColors.teal,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UlasanScreen(draft: draft),
                ),
              ),
              semanticLabel: 'Beri ulasan untuk terapis',
            ),
            const SizedBox(height: 10),
            Semantics(
              button: true,
              label: 'Butuh bantuan cepat, hubungi pusat layanan',
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pusat Layanan: 0812-0000-0000 (24 jam).'),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.support_agent_rounded,
                        size: 15,
                        color: Color(0xFFC94A4A),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Butuh Bantuan Cepat? ',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6A6378),
                        ),
                      ),
                      Text(
                        'Hubungi Pusat Layanan',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4D4564),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      children: <Widget>[
        // ---- Peta + status ----
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 184,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                const PkMapCanvas(route: true),
                Align(
                  alignment: const Alignment(0.42, -0.05),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: PkColors.teal,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.85),
                        width: 2.5,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: PkColors.teal.withValues(alpha: 0.35),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.two_wheeler_rounded,
                      size: 21,
                      color: Colors.white,
                    ),
                  ),
                ),
                // ETA
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x1A111827),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.timer_rounded,
                          size: 14,
                          color: PkColors.teal,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${t.etaMinutes} MENIT TIBA',
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: PkColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // GPS
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _Dot(),
                        SizedBox(width: 5),
                        Text(
                          'GPS AKTIF',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F3B3A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Tujuan
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: Color(0xFFC94A4A),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Tujuan: Rumah Anda',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: PkColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ---- Status perjalanan ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  _Dot(),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'SEDANG BERJALAN MENUJU LOKASI',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: PkColors.teal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              const Text(
                'Terapis Dalam Perjalanan',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  color: PkColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${t.name} (Terapis Netra Resmi) didampingi ${t.companion} '
                '(Pendamping Dinsos).',
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13.5,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: PkColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // ---- Kartu terapis ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: PkColors.mintSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 26,
                      color: PkColors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                t.name,
                                style: const TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: PkColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Color(0xFFD98C22),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              t.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB56A14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        PkTagBadge(
                          label: 'Terverifikasi',
                          icon: Icons.verified_rounded,
                          background: const Color(0xFFDDF7F1),
                          foreground: const Color(0xFF007D70),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          t.certification,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 12,
                            height: 1.35,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.accessibility_new_rounded,
                      iconColor: PkColors.teal,
                      label: 'PENDAMPING DINSOS',
                      value: t.companion,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _InfoTile(
                      icon: Icons.two_wheeler_rounded,
                      iconColor: const Color(0xFFD98C22),
                      label: 'ARMADA MOTOR',
                      value: t.plate,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ---- PIN tiba ----
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1E2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE3BD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.key_rounded,
                  size: 17,
                  color: Color(0xFF9A5B0B),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'PIN Tiba di Rumah',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B2118),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Sebutkan ke pendamping saat tiba',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 11,
                        color: Color(0xFF7A6A5C),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  t.pin,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Color(0xFF8A4B0F),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: const BoxDecoration(
        color: Color(0xFF0A8A73),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F0F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: Color(0xFF6C6A78),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: PkColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
