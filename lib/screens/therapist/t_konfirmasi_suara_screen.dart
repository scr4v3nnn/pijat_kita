import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import 't_pesanan_diterima_screen.dart';

/// T04 — Konfirmasi pesanan eyes-free (suara / nada / getar).
class KonfirmasiSuaraScreen extends StatefulWidget {
  const KonfirmasiSuaraScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<KonfirmasiSuaraScreen> createState() => _KonfirmasiSuaraScreenState();
}

class _KonfirmasiSuaraScreenState extends State<KonfirmasiSuaraScreen> {
  static const List<({IconData icon, String title, String subtitle})> _modes =
      <({IconData icon, String title, String subtitle})>[
        (
          icon: Icons.volume_up_rounded,
          title: 'Pengumuman Suara',
          subtitle: 'Aktif Membaca',
        ),
        (
          icon: Icons.notifications_active_rounded,
          title: 'Nada Khusus',
          subtitle: 'Melodi Frekuensi Tinggi',
        ),
        (
          icon: Icons.vibration_rounded,
          title: 'Getar Berulang',
          subtitle: 'Pola Getaran Kuat',
        ),
      ];

  int _mode = 0;
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Perintah suara diterima: “Terima”.')),
      );
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PesananDiterimaScreen(orderId: widget.orderId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ---- Badge ----
              const _PeachBadge(
                icon: Icons.visibility_off_outlined,
                label: 'AKSESIBILITAS EYES-FREE',
              ),
              const SizedBox(height: 5),
              const _PeachBadge(
                icon: Icons.verified_outlined,
                label: 'VERIFIKASI RESPONS',
              ),
              const SizedBox(height: 12),

              Semantics(
                header: true,
                child: const Text(
                  'Konfirmasi Pesanan',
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
              const SizedBox(height: 8),
              const Text(
                'Pilih metode respon atau konfirmasi langsung dengan suara.',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 15.5,
                  height: 1.4,
                  color: PkColors.inkSoft,
                ),
              ),
              const SizedBox(height: 16),

              // ---- Metode respon ----
              for (int i = 0; i < _modes.length; i++) ...<Widget>[
                PkSelectTile(
                  icon: _modes[i].icon,
                  iconBackground: PkColors.peachSoft,
                  iconColor: const Color(0xFF1C1F25),
                  title: _modes[i].title,
                  subtitle: _modes[i].subtitle,
                  selected: i == _mode,
                  onTap: () => setState(() => _mode = i),
                ),
                if (i != _modes.length - 1) const SizedBox(height: 10),
              ],

              const Spacer(),

              // ---- Status mikrofon ----
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _GreenDot(),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Mikrofon siap mendengarkan...',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: PkColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ---- Tombol konfirmasi suara ----
              Semantics(
                button: true,
                label: 'Konfirmasi dengan suara, ucapkan Terima',
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: double.infinity,
                    height: 74,
                    child: Material(
                      color: const Color(0xFF20283B),
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _busy ? null : _confirm,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 10, 12, 10),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const <Widget>[
                                    Text(
                                      'Konfirmasi dengan Suara',
                                      style: TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Ucapkan “Terima”',
                                      style: TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: PkColors.textOnDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4C566A),
                                  shape: BoxShape.circle,
                                ),
                                child: _busy
                                    ? const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.mic_rounded,
                                        size: 22,
                                        color: Colors.white,
                                      ),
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

class _PeachBadge extends StatelessWidget {
  const _PeachBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: PkColors.peachSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: const Color(0xFF111318)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
              color: Color(0xFF111318),
            ),
          ),
        ],
      ),
    );
  }
}

class _GreenDot extends StatelessWidget {
  const _GreenDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Color(0xFF0E7569),
        shape: BoxShape.circle,
      ),
    );
  }
}
