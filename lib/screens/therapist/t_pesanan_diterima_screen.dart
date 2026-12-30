import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_panggil_pendamping_screen.dart';

/// T05 — Pesanan diterima (detail pesanan aktif).
class PesananDiterimaScreen extends StatelessWidget {
  const PesananDiterimaScreen({super.key, required this.orderId});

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
        return PkFlowScaffold(
          title: 'Detail Pesanan Aktif',
          trailing: PkProfileDot(
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Profil terapis.'))),
          ),
          footer: PkBottomCta(
            child: _CompanionCta(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PanggilPendampingScreen(orderId: orderId),
                ),
              ),
            ),
          ),
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                const PkChip(
                  label: 'PESANAN TERKONFIRMASI',
                  dot: true,
                  background: PkColors.greenOkSoft,
                  foreground: Color(0xFF067647),
                  dotColor: Color(0xFF10B981),
                ),
                const PkChip(
                  label: 'STATUS AKTIF',
                  background: Color(0xFFE4E9F4),
                  foreground: PkColors.inkSoft,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: const Text(
                'Pesanan Diterima',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                  letterSpacing: -0.4,
                  color: PkColors.inkTitle,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Rincian pemesan telah tersimpan ke jadwal.',
              style: PkTheme.lead,
            ),
            const SizedBox(height: 18),

            // ---- Detail pemesan ----
            PkCard(
              radius: 16,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: <Widget>[
                  _DetailRow(
                    icon: Icons.person_rounded,
                    label: 'Nama Pemesan',
                    value: customerName,
                  ),
                  const Divider(
                    height: 1,
                    color: Color(0xFFEDF1F7),
                    indent: 62,
                  ),
                  _DetailRow(
                    icon: Icons.location_on_rounded,
                    label: 'Alamat Singkat',
                    value: o.addressShort,
                  ),
                  const Divider(
                    height: 1,
                    color: Color(0xFFEDF1F7),
                    indent: 62,
                  ),
                  _DetailRow(
                    icon: Icons.access_time_filled_rounded,
                    label: 'Jam Mulai',
                    value: 'Pukul ${o.scheduleTime} WIB',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ---- Pemberitahuan pendamping ----
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF3FB),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFBE1C5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      size: 19,
                      color: Color(0xFF8A4B20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Pendamping resmi Anda siap mengantar ke titik lokasi.',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF334155),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: PkColors.amberTile,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: PkColors.amberInk),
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
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: PkColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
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

/// Bar CTA gelap "Panggil Pendamping".
class _CompanionCta extends StatelessWidget {
  const _CompanionCta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Panggil pendamping untuk dijemput ke lokasi',
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: Material(
            color: PkColors.navyBar,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF334155),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.two_wheeler_rounded,
                        size: 21,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Panggil Pendamping',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 1),
                          Text(
                            'Untuk dijemput ke lokasi',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFF374151),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
