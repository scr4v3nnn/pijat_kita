import 'package:flutter/material.dart';

import '../../models/therapist.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_status_penjemputan_screen.dart';

/// T06 — Panggil pendamping (tombol oranye besar, ketuk dua kali).
class PanggilPendampingScreen extends StatefulWidget {
  const PanggilPendampingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<PanggilPendampingScreen> createState() =>
      _PanggilPendampingScreenState();
}

class _PanggilPendampingScreenState extends State<PanggilPendampingScreen> {
  bool _calling = false;

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _call() async {
    if (_calling) return;
    setState(() => _calling = true);
    _toast('Memanggil ${mockCompanion.name}…');
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _calling = false);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatusPenjemputanScreen(orderId: widget.orderId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const CompanionInfo c = mockCompanion;
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              // ---- Baris atas ----
              Row(
                children: <Widget>[
                  const PkChip(
                    label: 'Siaga Darurat',
                    dot: true,
                    background: PkColors.peachSoft2,
                    foreground: Color(0xFF5A3A0E),
                    dotColor: Color(0xFF5A3A0E),
                  ),
                  const SizedBox(width: 6),
                  const PkChip(
                    label: 'Aksesibilitas Suara',
                    icon: Icons.record_voice_over_rounded,
                    background: PkColors.peachSoft2,
                    foreground: Color(0xFF5A3A0E),
                    iconColor: Color(0xFF5A3A0E),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    label: 'Putar panduan suara',
                    child: Material(
                      color: const Color(0xFFE8EDF9),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _toast(
                          'Panduan suara: ketuk dua kali tombol oranye untuk '
                          'memanggil pendamping.',
                        ),
                        child: const SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            Icons.volume_up_rounded,
                            size: 18,
                            color: Color(0xFF243044),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ---- Judul ----
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Panggil Pendamping',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.3,
                    color: PkColors.inkTitle,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Butuh bantuan navigasi jalan menuju lokasi pelanggan?',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: PkColors.inkBody,
                  ),
                ),
              ),

              const Spacer(),

              // ---- Tombol oranye besar ----
              // `Semantics.onTap` memanggil pendamping supaya pengguna screen
              // reader (aktivasi = ketuk dua kali) juga bisa memanggil; pengguna
              // biasa tetap harus ketuk dua kali (sekali = petunjuk).
              Semantics(
                button: true,
                label: 'Panggil pendamping, ketuk dua kali',
                onTap: _call,
                child: ExcludeSemantics(
                  child: GestureDetector(
                    onDoubleTap: _call,
                    onTap: () => _toast('Ketuk dua kali untuk memanggil.'),
                    child: SizedBox(
                      width: 236,
                      height: 236,
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          Container(
                            width: 236,
                            height: 236,
                            decoration: const BoxDecoration(
                              color: PkColors.orangeHalo,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 208,
                            height: 208,
                            decoration: const BoxDecoration(
                              color: PkColors.orangeRing,
                              shape: BoxShape.circle,
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: _calling ? 186 : 172,
                            height: _calling ? 186 : 172,
                            decoration: BoxDecoration(
                              color: PkColors.orangeCore,
                              shape: BoxShape.circle,
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x33C67C00),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                const Icon(
                                  Icons.cell_tower_rounded,
                                  size: 40,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'PANGGIL\nPENDAMPING',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: PkTheme.fontFamily,
                                    fontSize: 15.5,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD48700),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'SINYAL AKTIF',
                                    style: TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---- Hint ketuk dua kali ----
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EDFC),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.touch_app_rounded,
                      size: 18,
                      color: Color(0xFFA96C16),
                    ),
                    SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'Ketuk dua kali untuk memanggil',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: PkColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ---- Kartu pendamping ----
              PkCard(
                radius: 15,
                padding: const EdgeInsets.fromLTRB(13, 12, 12, 12),
                child: Row(
                  children: <Widget>[
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFCE1BA),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            size: 26,
                            color: PkColors.amberInk,
                          ),
                        ),
                        Positioned(
                          right: -1,
                          bottom: -1,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              color: const Color(0xFF12A16D),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  c.name,
                                  style: const TextStyle(
                                    fontFamily: PkTheme.fontFamily,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: PkColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: Color(0xFF108B82),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${c.radiusLabel} • Siap Berangkat',
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 11.5,
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4E5968),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    PkTagBadge(
                      label: c.etaLabel,
                      background: PkColors.mintPill,
                      foreground: PkColors.mintPillInk,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---- Panggilan langsung ----
              Semantics(
                button: true,
                label: 'Panggilan langsung ke ${c.name}',
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: Material(
                      color: const Color(0xFF222B3A),
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _toast('Menghubungi ${c.name}…'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2E4750),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.phone_in_talk_rounded,
                                  size: 19,
                                  color: Color(0xFF5BD8C3),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Text(
                                      'Panggilan Langsung',
                                      style: TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Hubungi ${c.name} sekarang',
                                      style: const TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFFBEC7D2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 24,
                                color: Color(0xFF5BD8C3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
