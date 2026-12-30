import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'konfirmasi_screen.dart';

/// 09 — Jadwal layanan (langkah 5 dari 5).
class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  static const List<String> _allTimes = <String>[
    '10:00',
    '12:00',
    '14:00',
    '16:30',
    '19:00',
    '20:30',
  ];

  late bool _isNow = widget.draft.isNow;
  late ScheduleDate _date = widget.draft.date;
  late String _time = widget.draft.time;

  void _next() {
    widget.draft
      ..isNow = _isNow
      ..date = _date
      ..time = _time;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KonfirmasiScreen(draft: widget.draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PkFlowScaffold(
      title: 'Jadwal',
      trailing: PkRoundIconButton(
        icon: Icons.headset_mic_rounded,
        iconColor: PkColors.teal,
        semanticLabel: 'Bantuan jadwal',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bantuan: 0812-0000-0000 (24 jam).')),
        ),
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Lanjut ke Konfirmasi',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          onPressed: _next,
          semanticLabel: _isNow
              ? 'Lanjut ke konfirmasi, datang sekarang'
              : 'Lanjut ke konfirmasi, ${_date.day} ${_date.date} jam $_time',
        ),
      ),
      children: <Widget>[
        const PkStepHeader(step: 5, total: 5, label: 'Waktu'),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: const Text(
            'Kapan Anda Membutuhkan\nLayanan?',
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
          'Pilih sekarang langsung datang atau tentukan waktu nanti.',
          style: PkTheme.lead,
        ),
        const SizedBox(height: 16),

        // ---- Sekarang ----
        _ScheduleOption(
          selected: _isNow,
          icon: Icons.bolt_rounded,
          iconBackground: const Color(0xFFCFF3EE),
          iconColor: PkColors.teal,
          title: 'Sekarang (Segera Datang)',
          subtitle: 'Terapis & pendamping tiba dalam ~30–45 mnt',
          onTap: () => setState(() => _isNow = true),
        ),
        const SizedBox(height: 12),

        // ---- Jadwalkan nanti ----
        _ScheduleOption(
          selected: !_isNow,
          icon: Icons.edit_calendar_rounded,
          iconBackground: const Color(0xFFE6E9F8),
          iconColor: PkColors.inkBody,
          title: 'Jadwalkan Nanti',
          subtitle: 'Pilih hari & jam yang paling pas',
          onTap: () => setState(() => _isNow = false),
        ),
        const SizedBox(height: 16),

        // ---- Panel tanggal & jam ----
        IgnorePointer(
          ignoring: _isNow,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: _isNow ? 0.45 : 1,
            child: _DateTimePanel(
              date: _date,
              time: _time,
              times: _allTimes,
              onDate: (ScheduleDate d) => setState(() => _date = d),
              onTime: (String t) => setState(() => _time = t),
            ),
          ),
        ),
        if (_isNow) ...<Widget>[
          const SizedBox(height: 8),
          const Row(
            children: <Widget>[
              Icon(Icons.info_outline_rounded, size: 14, color: PkColors.muted),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Pilih “Jadwalkan Nanti” untuk menentukan tanggal & jam.',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12,
                    color: PkColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),

        const PkInfoPanel(
          icon: Icons.chat_bubble_outline_rounded,
          text:
              'Pengingat audio & teks via WhatsApp & SMS dikirimkan '
              'otomatis sesaat setelah konfirmasi.',
          highlights: <String>['WhatsApp & SMS'],
        ),
      ],
    );
  }
}

class _ScheduleOption extends StatelessWidget {
  const _ScheduleOption({
    required this.selected,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $subtitle',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFF3FBF9) : PkColors.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: selected
                    ? PkColors.teal.withValues(alpha: 0.45)
                    : const Color(0xFFE6EAF2),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 6,
                    color: selected ? PkColors.teal : Colors.transparent,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: iconBackground,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 23, color: iconColor),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontFamily: PkTheme.fontFamily,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: PkColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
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
                          PkRadioDot(selected: selected),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateTimePanel extends StatelessWidget {
  const _DateTimePanel({
    required this.date,
    required this.time,
    required this.times,
    required this.onDate,
    required this.onTime,
  });

  final ScheduleDate date;
  final String time;
  final List<String> times;
  final ValueChanged<ScheduleDate> onDate;
  final ValueChanged<String> onTime;

  @override
  Widget build(BuildContext context) {
    final List<String> row1 = times.take(3).toList();
    final List<String> row2 = times.skip(3).take(3).toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF1F8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.calendar_month_rounded,
                size: 17,
                color: PkColors.teal,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Pilih Tanggal',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PkColors.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFD7ECE8),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  date.day,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF084C44),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final ScheduleDate d in mockDates) ...<Widget>[
                Expanded(
                  child: _PickChip(
                    selected: d.date == date.date,
                    onTap: () => onDate(d),
                    semanticLabel: '${d.day} ${d.date}',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          d.day,
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: d.date == date.date
                                ? Colors.white
                                : PkColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          d.date,
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: d.date == date.date
                                ? Colors.white
                                : PkColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (d != mockDates.last) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              const Icon(
                Icons.access_time_rounded,
                size: 17,
                color: PkColors.teal,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Pilih Jam Tersedia',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PkColors.ink,
                  ),
                ),
              ),
              const Text(
                'WIB',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: PkColors.inkSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTimeRow(row1),
          if (row2.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            _buildTimeRow(row2),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeRow(List<String> items) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          Expanded(
            child: _PickChip(
              selected: items[i] == time,
              onTap: () => onTime(items[i]),
              semanticLabel: 'Jam ${items[i]} WIB',
              child: Text(
                items[i],
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: items[i] == time ? Colors.white : PkColors.ink,
                ),
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _PickChip extends StatelessWidget {
  const _PickChip({
    required this.selected,
    required this.onTap,
    required this.child,
    required this.semanticLabel,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? PkColors.teal : Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
