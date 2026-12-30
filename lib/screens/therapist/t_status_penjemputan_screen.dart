import 'package:flutter/material.dart';

import '../../data/therapist_store.dart';
import '../../models/therapist.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_tiba_di_lokasi_screen.dart';

/// T07 — Status penjemputan (pendamping menuju Anda).
class StatusPenjemputanScreen extends StatefulWidget {
  const StatusPenjemputanScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<StatusPenjemputanScreen> createState() =>
      _StatusPenjemputanScreenState();
}

class _StatusPenjemputanScreenState extends State<StatusPenjemputanScreen> {
  bool _busy = false;

  Future<void> _call() async {
    if (_busy) return;
    setState(() => _busy = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Menghubungi ${mockCompanion.name}… bel akan bergetar saat '
            'pendamping tiba.',
          ),
        ),
      );
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _busy = false);
    await TherapistStore.instance.markArrived();
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TibaDiLokasiScreen(orderId: widget.orderId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const CompanionInfo c = mockCompanion;
    return PkFlowScaffold(
      title: 'Navigasi Audio',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            button: true,
            label: 'Panduan suara navigasi',
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Pendamping menuju titik temu, estimasi 5 menit lagi.',
                  ),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.volume_up_rounded,
                  size: 22,
                  color: Color(0xFFB45309),
                ),
              ),
            ),
          ),
          const PkProfileDot(),
        ],
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Telepon Pendamping',
          icon: Icons.call_rounded,
          iconLeading: true,
          background: const Color(0xFF192333),
          height: 58,
          busy: _busy,
          onPressed: _busy ? null : _call,
          semanticLabel: 'Telepon pendamping ${c.fullName}',
        ),
      ),
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            const PkChip(
              label: 'Sedang Menuju Anda',
              dot: true,
              background: Color(0xFFDCFCE7),
              foreground: Color(0xFF15803D),
              dotColor: Color(0xFF16A34A),
            ),
            const PkChip(
              label: 'GPS Terhubung',
              icon: Icons.wifi_tethering_rounded,
              background: Color(0xFFEEF2F8),
              foreground: Color(0xFF334155),
              iconColor: Color(0xFF475569),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: const Text(
            'Pendamping Menuju Anda',
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.18,
              letterSpacing: -0.4,
              color: PkColors.inkTitle,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Petugas pendamping sedang dalam perjalanan menjemput.',
          style: PkTheme.lead,
        ),
        const SizedBox(height: 18),

        // ---- Kartu informasi ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: <Widget>[
              _InfoRow(
                icon: Icons.badge_rounded,
                label: 'NAMA PETUGAS',
                value: c.fullName,
              ),
              const Divider(height: 1, color: Color(0xFFEEF2F6), indent: 62),
              _InfoRow(
                icon: Icons.two_wheeler_rounded,
                label: 'ESTIMASI TIBA',
                value: '5 Menit Lagi',
                valueColor: const Color(0xFF15803D),
                trailing: const Icon(
                  Icons.autorenew_rounded,
                  size: 16,
                  color: Color(0xFF15803D),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEEF2F6), indent: 62),
              _InfoRow(
                icon: Icons.phone_in_talk_rounded,
                label: 'NOMOR TELEPON',
                value: c.phone,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- Banner getaran ----
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFFECF1FB),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFFFCE7CC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.vibration_rounded,
                  size: 16,
                  color: Color(0xFF9A3412),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Aplikasi akan bergetar saat pendamping tiba di titik temu.',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1E293B),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor = PkColors.inkTitle,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;
  final Widget? trailing;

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
            child: Icon(icon, size: 22, color: const Color(0xFFB45309)),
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
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: PkColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        value,
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: valueColor,
                        ),
                      ),
                    ),
                    if (trailing != null) ...<Widget>[
                      const SizedBox(width: 6),
                      trailing!,
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
