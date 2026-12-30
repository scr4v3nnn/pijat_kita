import 'package:flutter/material.dart';

import '../models/app_role.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/pk_widgets.dart';
import 'login_screen.dart';

/// 02 — Pilih peran.
///
/// Versi desain awal punya 3 pilihan (Pemesan, Terapis, Pengelola). Sesuai
/// permintaan, kini cukup 2: Pelanggan dan Mitra (terapis + pengelola).
class RoleSelectScreen extends StatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  AppRole _selected = AppRole.pelanggan;

  void _next() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(role: _selected)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // ---- Indikator langkah ----
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            const PkChip(
                              label: 'LANGKAH AWAL',
                              dot: true,
                              background: Color(0xFFE4F3EF),
                              foreground: Color(0xFF0D6354),
                              dotColor: Color(0xFF07836B),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: PkColors.periwinkle,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                '1 dari 3',
                                style: TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: PkColors.periwinkleInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // ---- Judul ----
                        Semantics(
                          header: true,
                          child: const Text(
                            'Pilih Peran Anda',
                            style: PkTheme.h1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih bagaimana Anda ingin menggunakan '
                          'PijatKita hari ini.',
                          style: PkTheme.lead,
                        ),

                        const Spacer(flex: 2),

                        // ---- Kartu peran ----
                        for (final AppRole role in AppRole.values) ...<Widget>[
                          _RoleCard(
                            role: role,
                            selected: role == _selected,
                            onTap: () => setState(() => _selected = role),
                          ),
                          if (role != AppRole.values.last)
                            const SizedBox(height: 12),
                        ],

                        const Spacer(flex: 3),

                        // ---- Catatan keamanan ----
                        const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 14,
                                color: PkColors.inkTitle,
                              ),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Verifikasi identitas terenkripsi & aman',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: PkTheme.fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: PkColors.inkTitle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // ---- CTA ----
                        PkPrimaryButton(
                          label: 'Lanjutkan',
                          icon: Icons.arrow_forward_rounded,
                          background: PkColors.navyButton,
                          onPressed: _next,
                          semanticLabel:
                              'Lanjutkan sebagai ${_selected.shortLabel}',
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
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final AppRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${role.title}. ${role.tag}. ${role.description}',
      child: ExcludeSemantics(
        child: PkCard(
          onTap: onTap,
          radius: 14,
          padding: const EdgeInsets.fromLTRB(16, 15, 14, 15),
          border: Border.all(
            color: selected
                ? role.tileInk.withValues(alpha: 0.35)
                : const Color(0xFFE9E9F4),
            width: selected ? 1.4 : 1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: role.tileBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(role.icon, size: 22, color: role.tileInk),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          role.title,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 19.5,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            color: PkColors.inkTitle,
                          ),
                        ),
                        const SizedBox(height: 4),
                        PkChip(
                          label: role.tag,
                          background: role.tagBg,
                          foreground: role.tagInk,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _RadioMark(selected: selected, color: role.tileInk),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                role.description,
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                  color: PkColors.inkBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected, required this.color});

  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? color : PkColors.radioIdle,
        shape: BoxShape.circle,
        boxShadow: selected
            ? <BoxShadow>[
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: selected
          ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
          : null,
    );
  }
}
