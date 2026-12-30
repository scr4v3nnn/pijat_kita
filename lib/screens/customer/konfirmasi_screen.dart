import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'pembayaran_screen.dart';

/// 10 — Konfirmasi pesanan.
class KonfirmasiScreen extends StatelessWidget {
  const KonfirmasiScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final TherapistInfo t =
        draft.assignedTherapist ??
        resolveTherapistForPreference(draft.preference.id);
    return PkFlowScaffold(
      title: 'Konfirmasi Pesanan',
      trailing: PkRoundIconButton(
        icon: Icons.headset_mic_rounded,
        iconColor: PkColors.teal,
        semanticLabel: 'Bantuan pesanan',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bantuan: 0812-0000-0000 (24 jam).')),
        ),
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Konfirmasi & Lanjut Bayar',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PembayaranScreen(draft: draft),
            ),
          ),
          semanticLabel:
              'Konfirmasi dan lanjut bayar, total ${rupiah(draft.total)}',
        ),
      ),
      children: <Widget>[
        const PkChip(
          label: 'LANGKAH TERAKHIR',
          icon: Icons.check_circle_outline_rounded,
          background: Color(0xFFFFF0D8),
          foreground: Color(0xFF7A4A00),
          iconColor: Color(0xFF7A4A00),
        ),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: const Text(
            'Periksa Pesanan Anda',
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: PkColors.inkTitle,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pastikan detail layanan dan lokasi sudah tepat.',
          style: PkTheme.lead,
        ),
        const SizedBox(height: 14),

        // ---- Detail pesanan ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Tile(
                    icon: draft.service.icon,
                    background: const Color(0xFFE6F2F0),
                    color: PkColors.teal,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                draft.serviceSummary,
                                style: const TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: PkColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              rupiah(draft.total),
                              style: const TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: PkColors.teal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          draft.service.description,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 12,
                            height: 1.35,
                            color: PkColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _DetailRow(
                icon: Icons.schedule_rounded,
                label: 'JADWAL SESI',
                value: draft.scheduleSummary,
              ),
              const SizedBox(height: 14),
              _DetailRow(
                icon: Icons.location_on_outlined,
                label: 'ALAMAT PANGGILAN',
                value: '${draft.addressLabel} • ${draft.addressShort}',
                subValue: draft.addressNote.isEmpty
                    ? null
                    : 'Patokan: ${draft.addressNote}',
              ),
              const SizedBox(height: 14),
              _DetailRow(
                icon: Icons.person_search_outlined,
                label: 'PREFERENSI TERAPIS',
                value: draft.preferenceLabel,
                subValue: draft.notes.isEmpty
                    ? null
                    : 'Catatan: ${draft.notes}',
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const _Tile(
                    icon: Icons.accessibility_new_rounded,
                    background: Color(0xFFFFEBD6),
                    color: Color(0xFF8A5B13),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: <Widget>[
                            const Text(
                              'Mitra Netra Resmi & Pendamping',
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: PkColors.ink,
                              ),
                            ),
                            PkTagBadge(
                              label: 'BERSERTIFIKAT',
                              background: const Color(0xFFD7F5EC),
                              foreground: PkColors.tealDeep,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${t.name} (berlisensi BNSP), '
                          'didampingi ${t.companion}.',
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 12,
                            height: 1.35,
                            color: PkColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ---- Rincian biaya ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Biaya Layanan',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                  Text(
                    rupiah(draft.total),
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: PkColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Transport & Pendamping',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                  const PkTagBadge(
                    label: 'GRATIS',
                    background: Color(0xFFD7F5EC),
                    foreground: PkColors.tealDeep,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    rupiah(BookingDraft.transportFee),
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    rupiah(0),
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: PkColors.teal,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 11),
                child: Divider(height: 1, color: Color(0xFFE5E7EB)),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: PkColors.ink,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Sudah termasuk asuransi & PPN',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF2F7D72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    rupiah(draft.total),
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: PkColors.teal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        const PkInfoPanel(
          icon: Icons.shield_rounded,
          background: Color(0xFFE1F5F0),
          iconBackground: PkColors.teal,
          iconColor: Colors.white,
          textColor: Color(0xFF0B5D52),
          text:
              'Dilengkapi pendamping resmi & kode verifikasi OTP aman saat '
              'tiba di lokasi.',
          highlights: <String>['OTP aman'],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.background,
    required this.color,
  });

  final IconData icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.subValue,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Tile(
          icon: icon,
          background: const Color(0xFFF1F0FA),
          color: PkColors.teal,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PkSectionLabel(label, color: PkColors.muted),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: PkColors.ink,
                ),
              ),
              if (subValue != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subValue!,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 11.5,
                    height: 1.35,
                    color: PkColors.inkSoft,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
