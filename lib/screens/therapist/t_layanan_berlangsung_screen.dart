import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../data/therapist_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';

/// T09 — Layanan pijat berlangsung (timer nyata dari waktu mulai sesi).
class LayananBerlangsungScreen extends StatefulWidget {
  const LayananBerlangsungScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<LayananBerlangsungScreen> createState() =>
      _LayananBerlangsungScreenState();
}

class _LayananBerlangsungScreenState extends State<LayananBerlangsungScreen> {
  bool _busy = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  CustomerOrder? get _order =>
      CustomerStore.instance.findOrderById(widget.orderId);

  Duration _remainingFor(CustomerOrder order) {
    final TherapistStore store = TherapistStore.instance;
    final Duration? left = store.remainingFor(order);
    if (left != null) return left;
    return Duration(minutes: order.durationMinutes);
  }

  static String _format(Duration d) {
    final int minutes = d.inMinutes;
    final int seconds = d.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  static String _spoken(Duration d) {
    final int minutes = d.inMinutes;
    final int seconds = d.inSeconds % 60;
    if (minutes == 0) return '$seconds detik';
    return '$minutes menit $seconds detik';
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    final TherapistEarning? earning = await TherapistStore.instance
        .completeService();
    if (!mounted) return;
    setState(() => _busy = false);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            earning == null
                ? 'Layanan selesai.'
                : 'Layanan selesai. Saldo bertambah '
                      '${rupiah(earning.therapistShare)}.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        CustomerStore.instance,
        TherapistStore.instance,
      ]),
      builder: (BuildContext context, Widget? _) {
        final CustomerOrder? order = _order;
        if (order == null) {
          return const Scaffold(
            body: Center(child: Text('Pesanan tidak ditemukan.')),
          );
        }
        final Duration total = Duration(minutes: order.durationMinutes);
        final Duration remaining = _remainingFor(order);
        final double progress = total.inSeconds == 0
            ? 0
            : (remaining.inSeconds / total.inSeconds).clamp(0.0, 1.0);

        return PkFlowScaffold(
          title: 'Sesi Pijat Berjalan',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Semantics(
                button: true,
                label: 'Panduan suara sesi',
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _toast('Sisa waktu sesi ${_spoken(remaining)}.'),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.volume_up_rounded,
                      size: 22,
                      color: Color(0xFF9B5B18),
                    ),
                  ),
                ),
              ),
              const PkProfileDot(),
            ],
          ),
          footer: PkBottomCta(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PkPrimaryButton(
                  label: 'Selesaikan Layanan',
                  icon: Icons.sports_score_rounded,
                  iconLeading: true,
                  background: const Color(0xFF1F233D),
                  height: 64,
                  radius: 18,
                  busy: _busy,
                  onPressed: _busy ? null : _finish,
                  semanticLabel: 'Selesaikan layanan pijat',
                ),
                const SizedBox(height: 10),
                const Text(
                  'KETUK UNTUK KONFIRMASI AKHIR PIJATAN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: Color(0xFF5B5A6B),
                  ),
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
                  label: 'SESI AKTIF',
                  dot: true,
                  background: Color(0xFFFFDEBF),
                  foreground: Color(0xFF4A2A00),
                  dotColor: Color(0xFF8A4A00),
                ),
                const PkChip(
                  label: 'TIMER BERJALAN',
                  icon: Icons.timer_rounded,
                  background: Color(0xFFB9F4E6),
                  foreground: Color(0xFF073F3A),
                  iconColor: Color(0xFF073F3A),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                '${order.serviceName} • ${order.orderCode}',
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  letterSpacing: -0.4,
                  color: PkColors.inkTitle,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fokus berikan pijatan terbaik untuk pelanggan Anda.',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 15,
                height: 1.45,
                color: Color(0xFF424153),
              ),
            ),
            const SizedBox(height: 18),

            // ---- Kartu timer ----
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x141F233D),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    right: -34,
                    top: -40,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE8D5),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    left: -40,
                    bottom: -42,
                    child: Container(
                      width: 118,
                      height: 118,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC7F7ED),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1EEFF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.timer_rounded,
                            size: 24,
                            color: Color(0xFF007A6B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          label: 'Sisa waktu sesi ${_spoken(remaining)}',
                          child: Text(
                            _format(remaining),
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 56,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                              letterSpacing: -1.5,
                              color: PkColors.inkTitle,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 9,
                            backgroundColor: const Color(0xFFE9E5F7),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              PkColors.teal,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Sisa Waktu Sesi (dari total '
                          '${order.durationMinutes} Menit)',
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF4B4A5D),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Semantics(
                          button: true,
                          label: 'Ucapkan sisa waktu sesi',
                          child: Material(
                            color: const Color(0xFFE7E3FF),
                            borderRadius: BorderRadius.circular(22),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _toast(
                                'Sisa waktu sesi: ${_spoken(remaining)} dari '
                                '${order.durationMinutes} menit.',
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 11,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.record_voice_over_rounded,
                                      size: 20,
                                      color: Color(0xFFB35A00),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Ucapkan Sisa Waktu',
                                      style: TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: PkColors.inkTitle,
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
              ),
            ),
            const SizedBox(height: 16),

            // ---- Notifikasi nada tenang ----
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EDFF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD2A4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      size: 21,
                      color: Color(0xFF3D2500),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Pemberitahuan Nada Tenang',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: PkColors.inkTitle,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bel pengingat otomatis akan berbunyi 10 menit '
                          'sebelum sesi berakhir (menit ke-'
                          '${order.durationMinutes - 10}).',
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 13,
                            height: 1.4,
                            color: Color(0xFF343447),
                          ),
                        ),
                      ],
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
