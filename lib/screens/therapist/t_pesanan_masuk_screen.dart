import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../data/therapist_store.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_konfirmasi_suara_screen.dart';

/// T03 — Panggilan pesanan masuk untuk satu pesanan pelanggan (countdown 30 dtk).
class PesananMasukScreen extends StatefulWidget {
  const PesananMasukScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<PesananMasukScreen> createState() => _PesananMasukScreenState();
}

class _PesananMasukScreenState extends State<PesananMasukScreen> {
  static const int _startSeconds = 30;

  int _seconds = _startSeconds;
  bool _armed = false;
  bool _busy = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
        _decline(timeout: true);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _decline({bool timeout = false}) {
    _timer?.cancel();
    if (_busy) return;
    TherapistStore.instance.decline(widget.orderId);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            timeout
                ? 'Waktu habis, pesanan dialihkan ke terapis lain.'
                : 'Pesanan ditolak. Anda tetap siap menerima pesanan lain.',
          ),
        ),
      );
  }

  Future<void> _accept() async {
    if (_busy) return;
    if (!_armed) {
      setState(() => _armed = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Ketuk sekali lagi untuk menerima pesanan.'),
          ),
        );
      return;
    }
    _timer?.cancel();
    setState(() => _busy = true);
    await TherapistStore.instance.accept(widget.orderId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => KonfirmasiSuaraScreen(orderId: widget.orderId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CustomerStore.instance,
      builder: (BuildContext context, Widget? _) {
        final CustomerOrder? order = CustomerStore.instance.findOrderById(
          widget.orderId,
        );
        if (order == null) {
          return const Scaffold(
            backgroundColor: PkColors.bg,
            body: Center(child: Text('Pesanan sudah tidak tersedia.')),
          );
        }
        return Scaffold(
          backgroundColor: PkColors.bg,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
                  child: PkTopBar(
                    title: 'Pesanan Masuk',
                    trailing: PkProfileDot(
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profil terapis.')),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: <Widget>[
                            const PkChip(
                              label: 'PANGGILAN MASUK',
                              dot: true,
                              background: Color(0xFFF5A623),
                              foreground: Color(0xFF1F2937),
                              dotColor: Colors.white,
                            ),
                            PkChip(
                              label: 'Sisa waktu: $_seconds detik',
                              icon: Icons.timer_outlined,
                              background: const Color(0xFFFDE3C8),
                              foreground: const Color(0xFF87501D),
                              iconColor: const Color(0xFF87501D),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          header: true,
                          child: const Text(
                            'Pesanan Baru',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              letterSpacing: -0.4,
                              color: PkColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kode pesanan ${order.orderCode}',
                          style: PkTheme.lead,
                        ),
                        const SizedBox(height: 14),
                        PkCard(
                          radius: 18,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: <Widget>[
                              _OrderRow(
                                icon: Icons.spa_rounded,
                                label: 'Jenis Layanan',
                                value: order.serviceName,
                              ),
                              const Divider(
                                height: 1,
                                color: Color(0xFFEEF0F4),
                                indent: 16,
                                endIndent: 16,
                              ),
                              _OrderRow(
                                icon: Icons.access_time_filled_rounded,
                                label: 'Durasi Sesi',
                                value: '${order.durationMinutes} Menit',
                              ),
                              const Divider(
                                height: 1,
                                color: Color(0xFFEEF0F4),
                                indent: 16,
                                endIndent: 16,
                              ),
                              _OrderRow(
                                icon: Icons.location_on_rounded,
                                label: 'Lokasi Pelanggan',
                                value: order.addressShort,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: PkColors.bg,
                    border: Border(top: BorderSide(color: PkColors.hairline)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          PkPrimaryButton(
                            label: _armed
                                ? 'KETUK LAGI UNTUK MENERIMA'
                                : 'TERIMA (Ketuk 2x)',
                            icon: Icons.check_circle_rounded,
                            iconLeading: true,
                            background: PkColors.teal,
                            height: 62,
                            radius: 15,
                            busy: _busy,
                            onPressed: _busy ? null : _accept,
                            semanticLabel: 'Terima pesanan, ketuk dua kali',
                          ),
                          const SizedBox(height: 12),
                          PkPrimaryButton(
                            label: 'TOLAK PESANAN',
                            icon: Icons.cancel_rounded,
                            iconLeading: true,
                            background: PkColors.rejectRed,
                            height: 62,
                            radius: 15,
                            elevated: false,
                            onPressed: _busy ? null : () => _decline(),
                            semanticLabel: 'Tolak pesanan',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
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
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: PkColors.peachSoft2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 23, color: const Color(0xFF9A5B1E)),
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
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: PkColors.ink,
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
