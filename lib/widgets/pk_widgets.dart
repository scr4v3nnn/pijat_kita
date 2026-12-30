import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_role.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Pil kecil untuk badge/label (uppercase, rapat).
class PkChip extends StatelessWidget {
  const PkChip({
    super.key,
    required this.label,
    this.background,
    this.foreground,
    this.leading,
    this.dot = false,
    this.dotColor,
    this.icon,
    this.iconColor,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final Widget? leading;
  final bool dot;
  final Color? dotColor;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final Color fg = foreground ?? PkColors.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? PkColors.periwinkle,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dot) ...<Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor ?? fg,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12.5, color: iconColor ?? fg),
            const SizedBox(width: 5),
          ],
          if (leading != null) ...<Widget>[leading!, const SizedBox(width: 5)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.45,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol lingkaran (kembali / bantuan).
class PkRoundIconButton extends StatelessWidget {
  const PkRoundIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.semanticLabel,
    this.iconColor = PkColors.ink,
    this.background = const Color(0xFFEEF1F8),
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final Color iconColor;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: 21, color: iconColor),
          ),
        ),
      ),
    );
  }
}

/// App bar kustom: tombol kembali bulat, judul tengah, aksi kanan opsional.
class PkTopBar extends StatelessWidget {
  const PkTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.fallbackBack = true,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool fallbackBack;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? back =
        onBack ??
        (fallbackBack && Navigator.of(context).canPop()
            ? () => Navigator.of(context).maybePop()
            : null);
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (back != null)
            Align(
              alignment: Alignment.centerLeft,
              child: PkRoundIconButton(
                icon: Icons.arrow_back_rounded,
                semanticLabel: 'Kembali',
                onPressed: back,
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60),
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: PkColors.ink,
                ),
              ),
            ),
          ),
          if (trailing != null)
            Align(alignment: Alignment.centerRight, child: trailing!),
        ],
      ),
    );
  }
}

/// Tombol utama (lebar penuh).
class PkPrimaryButton extends StatelessWidget {
  const PkPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.iconLeading = false,
    this.background = PkColors.navyButton,
    this.foreground = Colors.white,
    this.height = 56,
    this.radius = 16,
    this.elevated = true,
    this.busy = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool iconLeading;
  final Color background;
  final Color foreground;
  final double height;
  final double radius;
  final bool elevated;
  final bool busy;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !busy;
    final Color bg = enabled ? background : background.withValues(alpha: 0.45);

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: elevated && enabled
                  ? <BoxShadow>[
                      BoxShadow(
                        color: background.withValues(alpha: 0.22),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: bg,
              borderRadius: BorderRadius.circular(radius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: enabled ? onPressed : null,
                child: Center(
                  child: busy
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              foreground,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (icon != null && iconLeading) ...<Widget>[
                              Icon(icon, size: 19, color: foreground),
                              const SizedBox(width: 10),
                            ],
                            Text(
                              label,
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: foreground,
                              ),
                            ),
                            if (icon != null && !iconLeading) ...<Widget>[
                              const SizedBox(width: 9),
                              Icon(icon, size: 18, color: foreground),
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol sekunder (fill lembut).
class PkSoftButton extends StatelessWidget {
  const PkSoftButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.background = PkColors.biometricBg,
    this.foreground = PkColors.ink,
    this.iconColor = PkColors.teal,
    this.height = 56,
    this.radius = 16,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final Color iconColor;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      Icon(icon, size: 19, color: iconColor),
                      const SizedBox(width: 9),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kolom input dengan ikon di kiri, prefix opsional, dan pesan error.
class PkField extends StatelessWidget {
  const PkField({
    super.key,
    required this.controller,
    this.hintText,
    this.icon,
    this.iconColor = PkColors.muted,
    this.prefixText,
    this.obscureText = false,
    this.suffixIcon,
    this.onSuffixTap,
    this.suffixSemanticLabel,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.errorText,
    this.enabled = true,
    this.maxLength,
    this.semanticLabel,
    this.focusNode,
  });

  final TextEditingController controller;
  final String? hintText;
  final IconData? icon;
  final Color iconColor;
  final String? prefixText;
  final bool obscureText;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final String? suffixSemanticLabel;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final bool enabled;
  final int? maxLength;
  final String? semanticLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final bool hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: PkColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasError ? PkColors.danger : PkColors.hairline,
              width: hasError ? 1.4 : 1,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x0A0F172A),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 10),
              ],
              if (prefixText != null) ...<Widget>[
                Text(
                  prefixText!,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PkColors.ink,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  textCapitalization: textCapitalization,
                  autofillHints: autofillHints,
                  onSubmitted: onFieldSubmitted,
                  inputFormatters: inputFormatters,
                  maxLength: maxLength,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: PkColors.ink,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: hintText,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (suffixIcon != null)
                Semantics(
                  button: true,
                  label: suffixSemanticLabel,
                  child: InkResponse(
                    onTap: onSuffixTap,
                    radius: 22,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(
                        suffixIcon,
                        size: 20,
                        color: PkColors.inkSoft,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText!,
              style: const TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: PkColors.danger,
              ),
            ),
          ),
      ],
    );
  }
}

/// Panel informasi lembut (ikon bulat + teks, sebagian kata bisa ditebalkan).
class PkInfoPanel extends StatelessWidget {
  const PkInfoPanel({
    super.key,
    required this.icon,
    required this.text,
    this.highlights = const <String>[],
    this.iconColor = PkColors.teal,
    this.background = PkColors.infoPanel,
    this.iconBackground = PkColors.infoCircle,
    this.textColor = const Color(0xFF1E293B),
  });

  final IconData icon;
  final String text;
  final List<String> highlights;
  final Color iconColor;
  final Color background;
  final Color iconBackground;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final List<InlineSpan> spans = <InlineSpan>[];
    String rest = text;
    while (rest.isNotEmpty) {
      int best = -1;
      String bestWord = '';
      for (final String h in highlights) {
        final int i = rest.indexOf(h);
        if (i >= 0 && (best == -1 || i < best)) {
          best = i;
          bestWord = h;
        }
      }
      if (best == -1) {
        spans.add(TextSpan(text: rest));
        break;
      }
      if (best > 0) spans.add(TextSpan(text: rest.substring(0, best)));
      spans.add(
        TextSpan(
          text: bestWord,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
      rest = rest.substring(best + bestWord.length);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w400,
                  color: textColor,
                ),
                children: spans,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu putih dengan bayangan halus.
class PkCard extends StatelessWidget {
  const PkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 14,
    this.border,
    this.color = PkColors.surface,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final BoxBorder? border;
  final Color color;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x121B2238),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}

/// Pil peran terpilih + aksi "Ubah" (dipakai di layar Masuk & Daftar).
class PkRolePill extends StatelessWidget {
  const PkRolePill({super.key, required this.role, this.onChange});

  final AppRole role;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
      decoration: BoxDecoration(
        color: PkColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: PkColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: role.tileBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(role.icon, size: 16, color: role.tileInk),
          ),
          const SizedBox(width: 8),
          Text(
            role.shortLabel,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: PkColors.ink,
            ),
          ),
          if (onChange != null) ...<Widget>[
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: 'Ubah peran',
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onChange,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    'Ubah',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: PkColors.teal,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
