import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_sheets.dart';
import 'pilih_lokasi_screen.dart';

/// 06 — Pilih durasi (langkah 2 dari 5).
class PilihDurasiScreen extends StatefulWidget {
  const PilihDurasiScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PilihDurasiScreen> createState() => _PilihDurasiScreenState();
}

class _PilihDurasiScreenState extends State<PilihDurasiScreen> {
  late DurationOption _selected = widget.draft.duration;

  void _next() {
    widget.draft.duration = _selected;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PilihLokasiScreen(draft: widget.draft),
      ),
    );
  }

  void _readOptions() {
    final String summary = mockDurations
        .map((DurationOption d) => '${d.minutes} menit ${rupiah(d.price)}')
        .join(', ');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Layanan ${widget.draft.service.name}. Pilihan durasi: $summary. '
            'Saat ini terpilih ${_selected.label}.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bool voiceOn = CustomerStore.instance.settings.voiceNarration;
    return PkFlowScaffold(
      title: 'Pilih Durasi',
      trailing: PkProfileDot(
        onTap: () => showQuickCustomerProfileSheet(context),
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Lanjut ke Lokasi',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          onPressed: _next,
          semanticLabel: 'Lanjut ke lokasi, durasi terpilih ${_selected.label}',
        ),
      ),
      children: <Widget>[
        const PkStepHeader(step: 2, total: 5, label: 'Durasi'),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            const Text(
              'Pilih Durasi Pijat',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: PkColors.inkTitle,
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: 'Info durasi',
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Durasi lebih panjang memberi waktu pemulihan yang '
                      'lebih menyeluruh.',
                    ),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: PkColors.faint,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            const Icon(Icons.spa_rounded, size: 15, color: PkColors.teal),
            const SizedBox(width: 6),
            Text(
              'Layanan: ${widget.draft.service.name}',
              style: const TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: PkColors.inkBody,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        for (final DurationOption d in mockDurations) ...<Widget>[
          _DurationCard(
            option: d,
            selected: d.minutes == _selected.minutes,
            onTap: () => setState(() => _selected = d),
          ),
          const SizedBox(height: 12),
        ],

        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF0FA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: <Widget>[
              Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: PkColors.teal,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Termasuk minyak aromaterapi & kain higienis',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF344054),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ---- Bantuan suara ----
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            color: voiceOn ? const Color(0xFFF1FBF9) : PkColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: voiceOn
                  ? PkColors.teal.withValues(alpha: 0.4)
                  : PkColors.hairline,
            ),
          ),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.volume_up_rounded,
                size: 20,
                color: PkColors.teal,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Bantuan Suara & Narasi',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: PkColors.ink,
                      ),
                    ),
                    if (voiceOn)
                      const Text(
                        'Narasi otomatis aktif',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: PkColors.teal,
                        ),
                      ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Baca pilihan durasi',
                child: Material(
                  color: const Color(0xFFE7EDFC),
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _readOptions,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.record_voice_over_rounded,
                            size: 15,
                            color: PkColors.teal,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Baca Pilihan',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: PkColors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _DurationCard extends StatelessWidget {
  const _DurationCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final DurationOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label}. ${option.tagline}. ${rupiah(option.price)}',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFF3FBF9) : PkColors.surface,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: selected ? PkColors.teal : const Color(0xFFEEEEF7),
                width: selected ? 1.6 : 1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0x0F1B2238),
                  blurRadius: selected ? 16 : 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected ? PkColors.teal : const Color(0xFFEEF0FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.timer_outlined,
                    size: 22,
                    color: selected ? Colors.white : PkColors.inkSoft,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: <Widget>[
                          Text(
                            option.label,
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: PkColors.inkTitle,
                            ),
                          ),
                          if (option.badge != null)
                            PkTagBadge(
                              label: option.badge!.toUpperCase(),
                              icon: Icons.local_fire_department_rounded,
                              background: const Color(0xFFFDEBC8),
                              foreground: const Color(0xFF6B4A00),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.tagline,
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 12.5,
                          height: 1.35,
                          color: PkColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    PkRadioDot(selected: selected),
                    const SizedBox(height: 10),
                    Text(
                      rupiah(option.price),
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: selected ? PkColors.teal : PkColors.ink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
