import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../data/therapist_store.dart';
import '../../models/customer_models.dart';
import '../../models/therapist.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_layanan_berlangsung_screen.dart';

/// T08 — Sudah tiba di lokasi pelanggan.
class TibaDiLokasiScreen extends StatelessWidget {
  const TibaDiLokasiScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CustomerStore.instance,
      builder: (BuildContext context, Widget? _) {
        final CustomerOrder? o = CustomerStore.instance.findOrderById(orderId);
        if (o == null) {
          return const Scaffold(
            body: Center(child: Text('Pesanan tidak ditemukan.')),
          );
        }
        final String customerName = CustomerStore.instance.account.name;
        final String pocketNote = o.addressNote.isEmpty
            ? o.addressLabel
            : o.addressNote;
        return PkFlowScaffold(
          title: 'Detail Pesanan Aktif',
          trailing: PkProfileDot(
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Profil terapis.'))),
          ),
          footer: PkBottomCta(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PkSoftButton(
                  label: 'Saya Sudah Tiba',
                  icon: Icons.location_on_outlined,
                  background: PkColors.surface,
                  foreground: const Color(0xFF1B2536),
                  iconColor: const Color(0xFF1D2838),
                  height: 58,
                  onPressed: () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Kehadiran Anda dikonfirmasi ke pendamping.',
                        ),
                      ),
                    ),
                ),
                const SizedBox(height: 12),
                PkPrimaryButton(
                  label: 'Mulai Layanan',
                  icon: Icons.play_arrow_rounded,
                  iconLeading: true,
                  background: const Color(0xFF1E293B),
                  height: 60,
                  onPressed: () async {
                    await TherapistStore.instance.startService();
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            LayananBerlangsungScreen(orderId: orderId),
                      ),
                    );
                  },
                  semanticLabel: 'Mulai layanan pijat',
                ),
              ],
            ),
          ),
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                const PkChip(
                  label: 'TIBA DI TUJUAN',
                  icon: Icons.check_circle_rounded,
                  background: PkColors.greenOkSoft,
                  foreground: PkColors.greenOk,
                  iconColor: PkColors.greenOk,
                ),
                const PkChip(
                  label: 'SIAP LAYANAN',
                  icon: Icons.spa_rounded,
                  background: PkColors.peachSoft,
                  foreground: Color(0xFF6B3315),
                  iconColor: Color(0xFF6B3315),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: const Text(
                'Sudah Tiba di Lokasi',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                  letterSpacing: -0.4,
                  color: PkColors.inkTitle,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Konfirmasi kehadiran Anda bersama pendamping.',
              style: PkTheme.lead,
            ),
            const SizedBox(height: 18),

            // ---- Kartu pelanggan & paket ----
            PkCard(
              radius: 16,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: <Widget>[
                  _ArrivalRow(
                    icon: Icons.person_rounded,
                    label: 'PELANGGAN',
                    title: customerName,
                    subtitle: pocketNote,
                  ),
                  const Divider(
                    height: 1,
                    color: Color(0xFFE8ECF3),
                    indent: 16,
                    endIndent: 16,
                  ),
                  _ArrivalRow(
                    icon: Icons.self_improvement_rounded,
                    label: 'PAKET SESI',
                    title: '${o.serviceName} ${o.durationMinutes} Menit',
                    subtitle: 'Termasuk Aromaterapi Herbal',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---- Konfirmasi pendamping ----
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.verified_rounded,
                    size: 24,
                    color: Color(0xFF149447),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Pendamping ${mockCompanion.name} telah mengonfirmasi '
                      'kedatangan di lobi/pintu pelanggan.',
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF243044),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ArrivalRow extends StatelessWidget {
  const _ArrivalRow({
    required this.icon,
    required this.label,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String label;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: PkColors.peachSoft2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24, color: const Color(0xFF2A201B)),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF7A8494),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PkColors.inkTitle,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF5E6675),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
