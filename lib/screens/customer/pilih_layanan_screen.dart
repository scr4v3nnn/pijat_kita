import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_sheets.dart';
import 'pilih_durasi_screen.dart';

/// 05 — Pilih layanan (langkah 1 dari 5).
class PilihLayananScreen extends StatefulWidget {
  const PilihLayananScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PilihLayananScreen> createState() => _PilihLayananScreenState();
}

class _PilihLayananScreenState extends State<PilihLayananScreen> {
  late MassageService _selected = widget.draft.service;

  void _next() {
    widget.draft.service = _selected;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PilihDurasiScreen(draft: widget.draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PkFlowScaffold(
      title: 'Pilih Layanan',
      trailing: PkProfileDot(
        onTap: () => showQuickCustomerProfileSheet(context),
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Lanjut ke Durasi',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          onPressed: _next,
          semanticLabel: 'Lanjut ke durasi, layanan terpilih ${_selected.name}',
        ),
      ),
      children: <Widget>[
        const PkStepHeader(step: 1, total: 5, label: 'Layanan'),
        const SizedBox(height: 18),
        Semantics(
          header: true,
          child: const Text(
            'Pilih Jenis Layanan',
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: PkColors.inkTitle,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          children: <Widget>[
            Icon(Icons.verified_rounded, size: 15, color: PkColors.teal),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Terapis disabilitas netra tersertifikasi BNSP',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: PkColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        for (final MassageService s in mockServices) ...<Widget>[
          PkSelectTile(
            icon: s.icon,
            iconBackground: s.isPopular
                ? const Color(0xFFE6F2F0)
                : const Color(0xFFEEF0FA),
            iconColor: s.isPopular ? PkColors.teal : PkColors.inkSoft,
            title: s.name,
            subtitle: s.description,
            note: 'Mulai ${rupiah(mockDurations.first.price)} • 60–120 Menit',
            noteColor: s.id == _selected.id ? PkColors.teal : PkColors.muted,
            badge: s.tag == null
                ? null
                : PkTagBadge(
                    label: s.tag!,
                    background: s.isPopular
                        ? PkTagStyle.peach.bg
                        : PkTagStyle.lavender.bg,
                    foreground: s.isPopular
                        ? PkTagStyle.peach.fg
                        : PkTagStyle.lavender.fg,
                  ),
            selected: s.id == _selected.id,
            onTap: () => setState(() => _selected = s),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        const PkInfoPanel(
          icon: Icons.touch_app_outlined,
          text:
              'Dikerjakan oleh juru pijat tunanetra terlatih dengan kepekaan '
              'taktil istimewa.',
        ),
      ],
    );
  }
}
