import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../data/therapist_store.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_layanan_berlangsung_screen.dart';
import 't_pesanan_diterima_screen.dart';
import 't_tiba_di_lokasi_screen.dart';

/// T10 — Jadwal terapis hari ini (isi tab "Jadwal"), dari pesanan nyata.
class TherapistScheduleTab extends StatelessWidget {
  const TherapistScheduleTab({super.key});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  static const List<String> _days = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static const List<String> _months = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String todayLabel(DateTime now) =>
      '${_days[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}';

  static String _sessionLabel(String time) {
    final int hour = int.tryParse(time.split(':').first) ?? 0;
    if (hour < 11) return 'SESI PAGI';
    if (hour < 15) return 'SESI SIANG';
    if (hour < 18) return 'SESI SORE';
    return 'SESI MALAM';
  }

  static String _timeRange(CustomerOrder order) {
    final List<String> parts = order.scheduleTime.split(':');
    final int hour = int.tryParse(parts.first) ?? 0;
    final int minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final int startMinutes = hour * 60 + minute;
    final int endMinutes = startMinutes + order.durationMinutes;
    String fmt(int m) =>
        '${(m ~/ 60 % 24).toString().padLeft(2, '0')}:'
        '${(m % 60).toString().padLeft(2, '0')}';
    return '${fmt(startMinutes)} - ${fmt(endMinutes)} WIB';
  }

  static String statusLabel(OrderStatus status) => switch (status) {
    OrderStatus.waitingTherapist => 'Menunggu',
    OrderStatus.onTheWay => 'Segera Tiba',
    OrderStatus.arrived => 'Tiba di Lokasi',
    OrderStatus.inProgress => 'Berlangsung',
    OrderStatus.completed => 'Selesai',
    OrderStatus.cancelled => 'Dibatalkan',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        CustomerStore.instance,
        TherapistStore.instance,
      ]),
      builder: (BuildContext context, Widget? _) {
        final TherapistStore store = TherapistStore.instance;
        final List<CustomerOrder> sessions = store.todaySessions;
        final DateTime now = DateTime.now();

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
                  PkChip(
                    label: todayLabel(now),
                    icon: Icons.calendar_today_rounded,
                    background: PkColors.peachSoft,
                    foreground: const Color(0xFF3B2A1E),
                    iconColor: const Color(0xFF3B2A1E),
                  ),
                  PkChip(
                    label: 'Total ${sessions.length} Sesi',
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
                      sessions.isEmpty
                          ? 'Belum ada sesi terjadwal hari ini.'
                          : '${sessions.length} sesi hari ini: '
                                '${sessions.map((CustomerOrder o) => '${o.scheduleTime} ${o.serviceName}').join(', ')}.',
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

              if (sessions.isEmpty)
                PkCard(
                  radius: 18,
                  padding: const EdgeInsets.all(18),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.event_available_rounded,
                        size: 28,
                        color: PkColors.teal,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum ada sesi hari ini',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: PkColors.inkTitle,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Pesanan yang Anda terima dari pelanggan akan muncul '
                        'di sini lengkap dengan jam dan lokasinya.',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 13,
                          height: 1.45,
                          color: PkColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (int i = 0; i < sessions.length; i++) ...<Widget>[
                  _SessionCard(
                    order: sessions[i],
                    timeRange: _timeRange(sessions[i]),
                    sessionLabel: _sessionLabel(sessions[i].scheduleTime),
                    iconIndex: i,
                    isNext:
                        sessions[i].status == OrderStatus.onTheWay ||
                        sessions[i].status == OrderStatus.arrived ||
                        sessions[i].status == OrderStatus.inProgress,
                    onTap: () => _openOrder(context, sessions[i]),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }

  void _openOrder(BuildContext context, CustomerOrder order) {
    final OrderStatus st = order.status;
    if (st == OrderStatus.inProgress) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LayananBerlangsungScreen(orderId: order.id),
        ),
      );
    } else if (st == OrderStatus.arrived) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TibaDiLokasiScreen(orderId: order.id),
        ),
      );
    } else if (st == OrderStatus.onTheWay) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PesananDiterimaScreen(orderId: order.id),
        ),
      );
    } else {
      _toast(
        context,
        '${order.serviceName} • ${order.addressShort} '
        '(${statusLabel(st)})',
      );
    }
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.order,
    required this.timeRange,
    required this.sessionLabel,
    required this.iconIndex,
    required this.isNext,
    required this.onTap,
  });

  final CustomerOrder order;
  final String timeRange;
  final String sessionLabel;
  final int iconIndex;
  final bool isNext;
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
    final String statusLabel = TherapistScheduleTab.statusLabel(order.status);
    final bool done = order.status == OrderStatus.completed;
    return Semantics(
      button: true,
      label:
          '$timeRange, ${order.serviceName} di ${order.addressShort}, '
          '$statusLabel',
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
                      color: isNext
                          ? PkColors.peachSoft
                          : PkColors.lavenderPanel,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _icons[iconIndex % _icons.length],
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
                          timeRange,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: PkColors.inkTitle,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sessionLabel,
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
                  _StatusChip(
                    label: statusLabel,
                    highlight: isNext,
                    done: done,
                  ),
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
                        _serviceIcons[iconIndex % _serviceIcons.length],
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
                            '${order.serviceName} '
                            '${order.durationMinutes} Mnt',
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
                                  order.addressShort,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                        color: isNext ? PkColors.teal : const Color(0xFFE8ECFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isNext
                            ? Icons.assignment_ind_rounded
                            : Icons.chevron_right_rounded,
                        size: 21,
                        color: isNext ? Colors.white : PkColors.inkTitle,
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
  const _StatusChip({
    required this.label,
    required this.highlight,
    required this.done,
  });

  final String label;
  final bool highlight;
  final bool done;

  @override
  Widget build(BuildContext context) {
    if (highlight) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE7CD),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFF59E0B),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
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
    if (done) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: PkColors.greenOkSoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: PkTheme.fontFamily,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: PkColors.greenOk,
          ),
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
        label,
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
