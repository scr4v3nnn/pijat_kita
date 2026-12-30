import 'package:flutter/material.dart';

import '../../models/therapist.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_pesanan_diterima_screen.dart';

/// T10 — Jadwal terapis hari ini (isi tab "Jadwal").
class TherapistScheduleTab extends StatelessWidget {
  const TherapistScheduleTab({super.key});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // ---- App bar ----
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F0FB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  size: 22,
                  color: PkColors.teal,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Jadwal Terapis',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: PkColors.inkTitle,
                  ),
                ),
              ),
              const Icon(
                Icons.hearing_rounded,
                size: 24,
                color: Color(0xFFB45309),
              ),
              const SizedBox(width: 8),
              PkProfileDot(onTap: () => _toast(context, 'Profil terapis.')),
            ],
          ),
          const SizedBox(height: 12),

          // ---- Chip tanggal & jumlah sesi ----
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              const PkChip(
                label: 'Kamis, 24 Oktober',
                icon: Icons.calendar_today_rounded,
                background: PkColors.peachSoft,
                foreground: Color(0xFF3B2A1E),
                iconColor: Color(0xFF3B2A1E),
              ),
              PkChip(
                label: 'Total ${mockScheduleSessions.length} Sesi',
                icon: Icons.auto_awesome_rounded,
                background: PkColors.peachSoft,
                foreground: const Color(0xFF3B2A1E),
                iconColor: const Color(0xFF3B2A1E),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Semantics(
            header: true,
            child: const Text(
              'Jadwal Hari Ini',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 27,
                fontWeight: FontWeight.w800,
                height: 1.2,
                letterSpacing: -0.4,
                color: PkColors.inkTitle,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Daftar sesi terapi yang telah dijadwalkan.',
            style: PkTheme.lead,
          ),
          const SizedBox(height: 16),

          // ---- Banner suara ----
          Semantics(
            button: true,
            label: 'Ucapkan ringkasan jadwal hari ini',
            child: Material(
              color: PkColors.lavenderPanel,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _toast(
                  context,
                  '3 sesi hari ini: 14:00 Relaksasi, 16:30 Refleksi, '
                  '19:00 Pegal Linu.',
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.hearing_rounded,
                        size: 22,
                        color: PkColors.teal,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Ucapkan ringkasan jadwal hari ini',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: PkColors.inkTitle,
                          ),
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: PkColors.teal,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.volume_up_rounded,
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ---- Kartu sesi ----
          for (final ScheduleSession s in mockScheduleSessions) ...<Widget>[
            _SessionCard(
              session: s,
              onTap: () {
                if (s.isNext) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PesananDiterimaScreen(),
                    ),
                  );
                } else {
                  _toast(context, '${s.service} • ${s.location} (${s.status})');
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.onTap});

  final ScheduleSession session;
  final VoidCallback onTap;

  static const List<IconData> _icons = <IconData>[
    Icons.access_time_filled_rounded,
    Icons.access_time_rounded,
    Icons.schedule_rounded,
  ];

  static const List<IconData> _serviceIcons = <IconData>[
    Icons.self_improvement_rounded,
    Icons.directions_walk_rounded,
    Icons.fitness_center_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          '${session.timeRange}, ${session.service} di '
          '${session.location}, ${session.status}',
      child: ExcludeSemantics(
        child: PkCard(
          onTap: onTap,
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: session.isNext
                          ? PkColors.peachSoft
                          : PkColors.lavenderPanel,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _icons[session.iconIndex % _icons.length],
                      size: 20,
                      color: PkColors.inkTitle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          session.timeRange,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: PkColors.inkTitle,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          session.sessionLabel,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: PkColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(session: session),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PkColors.lavenderPanel,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: PkColors.peachSoft2,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        _serviceIcons[session.iconIndex % _serviceIcons.length],
                        size: 18,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            session.service,
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: PkColors.inkTitle,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.location_on_outlined,
                                size: 13,
                                color: PkColors.muted,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  session.location,
                                  style: const TextStyle(
                                    fontFamily: PkTheme.fontFamily,
                                    fontSize: 12,
                                    color: PkColors.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: session.isNext
                            ? PkColors.teal
                            : const Color(0xFFE8ECFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        session.isNext
                            ? Icons.assignment_ind_rounded
                            : Icons.chevron_right_rounded,
                        size: 21,
                        color: session.isNext
                            ? Colors.white
                            : PkColors.inkTitle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.session});

  final ScheduleSession session;

  @override
  Widget build(BuildContext context) {
    if (session.isNext) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE7CD),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Dot(),
            SizedBox(width: 5),
            Text(
              'Segera Tiba',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF3B2A1E),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF0FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        session.status,
        style: const TextStyle(
          fontFamily: PkTheme.fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: PkColors.inkTitle,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Color(0xFFF59E0B),
        shape: BoxShape.circle,
      ),
    );
  }
}
