import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'pk_widgets.dart';

/// Kerangka layar alur booking: app bar + isi scroll + CTA menempel di bawah.
class PkFlowScaffold extends StatelessWidget {
  const PkFlowScaffold({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
    this.footer,
    this.onBack,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 16),
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;
  final Widget? footer;
  final VoidCallback? onBack;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
              child: PkTopBar(title: title, trailing: trailing, onBack: onBack),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}

/// Area CTA bawah yang menempel (tidak ikut scroll).
class PkBottomCta extends StatelessWidget {
  const PkBottomCta({super.key, required this.child, this.note});

  final Widget child;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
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
              child,
              if (note != null) ...<Widget>[const SizedBox(height: 8), note!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol bulat profil teal untuk app bar.
class PkProfileDot extends StatelessWidget {
  const PkProfileDot({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Profil saya',
      child: Material(
        color: PkColors.teal,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              Icons.person_outline_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Header langkah: pil "LANGKAH x DARI y" + bar progres bersegmen.
class PkStepHeader extends StatelessWidget {
  const PkStepHeader({
    super.key,
    required this.step,
    required this.total,
    required this.label,
    this.trailing,
  });

  final int step;
  final int total;
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            PkChip(
              label: 'LANGKAH $step DARI $total',
              dot: true,
              background: const Color(0xFFDCF1EE),
              foreground: const Color(0xFF0B5F56),
              dotColor: PkColors.teal,
            ),
            const Spacer(),
            trailing ??
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: PkColors.inkSoft,
                  ),
                ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            for (int i = 0; i < total; i++) ...<Widget>[
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < step ? PkColors.teal : const Color(0xFFE4E7F3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (i != total - 1) const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }
}

/// Badge kecil (POPULER / KHUSUS / CEPAT / dll).
class PkTagBadge extends StatelessWidget {
  const PkTagBadge({
    super.key,
    required this.label,
    this.background = const Color(0xFFFBE6CE),
    this.foreground = const Color(0xFF8A4B18),
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 11, color: foreground),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Titik radio / centang untuk kartu yang bisa dipilih.
class PkRadioDot extends StatelessWidget {
  const PkRadioDot({
    super.key,
    required this.selected,
    this.activeColor = PkColors.teal,
    this.size = 24,
  });

  final bool selected;
  final Color activeColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? activeColor : const Color(0xFFE4E8F5),
        shape: BoxShape.circle,
        boxShadow: selected
            ? <BoxShadow>[
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.28),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: selected
          ? Icon(Icons.check_rounded, size: size * 0.62, color: Colors.white)
          : null,
    );
  }
}

/// Kartu pilihan (layanan / durasi / preferensi / pembayaran).
class PkSelectTile extends StatelessWidget {
  const PkSelectTile({
    super.key,
    required this.title,
    this.subtitle,
    this.note,
    this.noteColor = PkColors.teal,
    this.icon,
    this.iconBackground = const Color(0xFFEEF0FA),
    this.iconColor = PkColors.inkSoft,
    this.selected = false,
    this.onTap,
    this.badge,
    this.trailing,
    this.activeColor = PkColors.teal,
    this.dense = false,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final String? note;
  final Color noteColor;
  final IconData? icon;
  final Color iconBackground;
  final Color iconColor;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? badge;
  final Widget? trailing;
  final Color activeColor;
  final bool dense;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final double tile = dense ? 40 : 46;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? '$title. ${subtitle ?? ''}',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: 13,
              vertical: dense ? 11 : 13,
            ),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFF5F8FF) : PkColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? activeColor : const Color(0xFFEEEEF7),
                width: selected ? 1.6 : 1,
              ),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0D1B2238),
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Container(
                    width: tile,
                    height: tile,
                    decoration: BoxDecoration(
                      color: selected ? activeColor : iconBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: tile * 0.5,
                      color: selected ? Colors.white : iconColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: <Widget>[
                          Text(
                            title,
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: dense ? 15 : 16,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: PkColors.inkTitle,
                            ),
                          ),
                          ?badge,
                        ],
                      ),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 12.5,
                            height: 1.35,
                            fontWeight: FontWeight.w400,
                            color: PkColors.inkSoft,
                          ),
                        ),
                      ],
                      if (note != null) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          note!,
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 12.5,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: noteColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                trailing ??
                    PkRadioDot(selected: selected, activeColor: activeColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Judul bagian kecil (uppercase) untuk kartu.
class PkSectionLabel extends StatelessWidget {
  const PkSectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: PkTheme.fontFamily,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: color ?? PkColors.muted,
      ),
    );
  }
}
