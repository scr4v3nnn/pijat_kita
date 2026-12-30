import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/pk_logo.dart';
import '../widgets/pk_widgets.dart';
import 'role_select_screen.dart';

/// 01 — Splash / onboarding pembuka.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _start(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RoleSelectScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.dark,
      body: Stack(
        children: <Widget>[
          // Cahaya ambient: teal di kanan atas, amber hangat di kiri bawah.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.85, -0.72),
                  radius: 0.95,
                  colors: <Color>[
                    PkColors.darkTealGlow.withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.9, 0.45),
                  radius: 0.9,
                  colors: <Color>[
                    PkColors.darkAmberGlow.withValues(alpha: 0.4),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            // ---- Badge aksesibilitas ----
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: _DarkChip(
                                        icon: Icons.verified_rounded,
                                        label: 'AKSESIBILITAS TERUJI',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: const _DarkChip(
                                        dot: true,
                                        label: 'WCAG 2.1 AAA',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(flex: 2),

                            // ---- Logo ----
                            Semantics(
                              label: 'Logo PijatKita',
                              child: const PkLogoTile(size: 104, glow: true),
                            ),
                            const SizedBox(height: 22),

                            // ---- Wordmark ----
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: Colors.white,
                                ),
                                children: <InlineSpan>[
                                  TextSpan(text: 'Pijat'),
                                  TextSpan(
                                    text: 'Kita',
                                    style: TextStyle(color: PkColors.mint),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),

                            const Text(
                              'Layanan Pijat Profesional\nDisabilitas Netra',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 20.5,
                                fontWeight: FontWeight.w700,
                                height: 1.32,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'Keahlian terapis profesional dengan '
                                'sertifikasi resmi dan standar etika '
                                'tertinggi.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                  color: Color(0xFFA9B6C9),
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),

                            // ---- Pil fitur ----
                            const _FeaturePill(
                              icon: Icons.volume_up_rounded,
                              label: 'Ramah Screen Reader',
                              color: PkColors.mint,
                            ),
                            const SizedBox(height: 12),
                            const _FeaturePill(
                              icon: Icons.check_rounded,
                              label: 'Terverifikasi Organisasi',
                              color: PkColors.darkNodeText,
                            ),

                            const Spacer(flex: 3),

                            // ---- CTA ----
                            PkPrimaryButton(
                              label: 'Mulai',
                              icon: Icons.arrow_forward_rounded,
                              background: PkColors.tealBright,
                              height: 56,
                              onPressed: () => _start(context),
                              semanticLabel: 'Mulai, lanjut ke pilihan peran',
                            ),
                            const SizedBox(height: 14),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(
                                  Icons.touch_app_outlined,
                                  size: 14,
                                  color: Color(0xFF67E8F9),
                                ),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Ketuk dua kali untuk navigasi cepat',
                                    style: TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFFA9B6C9),
                                    ),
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
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkChip extends StatelessWidget {
  const _DarkChip({required this.label, this.icon, this.dot = false});

  final String label;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: PkColors.darkNode.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dot) ...<Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF4FD1C5),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12.5, color: const Color(0xFF4FD1C5)),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: PkColors.darkNodeText,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 44,
      decoration: BoxDecoration(
        color: PkColors.darkNode.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
