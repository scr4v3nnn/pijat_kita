import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'lacak_screen.dart';

/// 12 — Pembayaran.
class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  late PaymentMethod _selected = widget.draft.payment;
  bool _busy = false;

  Future<void> _pay() async {
    widget.draft.payment = _selected;
    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => LacakScreen(draft: widget.draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BookingDraft draft = widget.draft;
    return PkFlowScaffold(
      title: 'Pembayaran',
      trailing: PkRoundIconButton(
        icon: Icons.headset_mic_rounded,
        iconColor: PkColors.teal,
        semanticLabel: 'Bantuan pembayaran',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bantuan: 0812-0000-0000 (24 jam).')),
        ),
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Bayar Sekarang (${rupiah(draft.total)})',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          busy: _busy,
          onPressed: _busy ? null : _pay,
          semanticLabel:
              'Bayar sekarang ${rupiah(draft.total)} dengan ${_selected.title}',
        ),
      ),
      children: <Widget>[
        // ---- Ringkasan tagihan ----
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Total Tagihan',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: PkColors.inkSoft,
                      ),
                    ),
                  ),
                  PkTagBadge(
                    label: 'Sesi ${draft.duration.minutes} Menit',
                    background: const Color(0xFFD5F5EE),
                    foreground: PkColors.tealDeep,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                rupiah(draft.total),
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: PkColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih cara pembayaran yang nyaman untuk Anda',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13,
                  color: PkColors.inkBody,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- Metode pembayaran ----
        for (final PaymentMethod m in mockPaymentMethods) ...<Widget>[
          PkSelectTile(
            icon: m.icon,
            iconBackground: const Color(0xFFEEF0FA),
            iconColor: PkColors.inkSoft,
            title: m.title,
            subtitle: m.channels,
            note: m.note,
            noteColor: m.highlight ? PkColors.teal : PkColors.inkBody,
            badge: m.badge == null
                ? null
                : PkTagBadge(
                    label: m.badge!,
                    background: const Color(0xFFE0F2FE),
                    foreground: const Color(0xFF0D5C6B),
                  ),
            selected: m.id == _selected.id,
            onTap: () => setState(() => _selected = m),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),

        const PkInfoPanel(
          icon: Icons.verified_user_rounded,
          background: Color(0xFFE5EBFB),
          iconColor: Color(0xFF0A7A65),
          text:
              '100% amanah & transparan. Biaya sudah termasuk bagi hasil adil '
              'untuk terapis disabilitas netra & pendamping operasional.',
          highlights: <String>['100% amanah & transparan.'],
        ),
      ],
    );
  }
}
