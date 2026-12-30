import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';

/// 13 — Ulasan setelah sesi selesai (tersimpan ke database lokal).
class UlasanScreen extends StatefulWidget {
  const UlasanScreen({super.key, required this.draft, this.orderId});

  final BookingDraft draft;
  final String? orderId;

  @override
  State<UlasanScreen> createState() => _UlasanScreenState();
}

class _UlasanScreenState extends State<UlasanScreen> {
  static const List<String> _mood = <String>[
    'Kecewa',
    'Kurang Memuaskan',
    'Cukup Baik',
    'Memuaskan & Profesional',
    'Sangat Memuaskan & Profesional',
  ];

  static const List<({String label, IconData icon})> _tags =
      <({String label, IconData icon})>[
        (label: 'Ramah & Sopan', icon: Icons.sentiment_satisfied_alt_rounded),
        (label: 'Pijatan Pas & Mantap', icon: Icons.spa_rounded),
        (label: 'Tepat Waktu', icon: Icons.schedule_rounded),
        (label: 'Hati-hati & Teliti', icon: Icons.favorite_border_rounded),
      ];

  final TextEditingController _note = TextEditingController();
  final Set<String> _liked = <String>{
    'Ramah & Sopan',
    'Pijatan Pas & Mantap',
    'Tepat Waktu',
  };
  int _rating = 5;
  bool _busy = false;

  String? get _effectiveOrderId => widget.orderId ?? widget.draft.orderId;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _finish({required bool sent}) async {
    if (!sent) {
      await CustomerStore.instance.completeOrderWithoutReview(
        _effectiveOrderId,
      );
    }
    if (!mounted) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    // Kembali ke halaman dasar (Beranda pelanggan di router), bukan ke Splash.
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            sent
                ? 'Terima kasih! Ulasan Anda sudah terkirim.'
                : 'Ulasan dilewati. Sampai jumpa lagi!',
          ),
        ),
      );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    await Future.wait<void>(<Future<void>>[
      CustomerStore.instance.submitReview(
        orderId: _effectiveOrderId,
        draft: widget.draft,
        rating: _rating,
        likedTags: _liked.toList(),
        comment: _note.text,
      ),
      Future<void>.delayed(const Duration(milliseconds: 600)),
    ]);
    if (!mounted) return;
    setState(() => _busy = false);
    await _finish(sent: true);
  }

  @override
  Widget build(BuildContext context) {
    final BookingDraft d = widget.draft;
    final CustomerOrder? existingOrder = CustomerStore.instance.findOrderById(
      _effectiveOrderId,
    );
    final String therapistName =
        existingOrder?.therapistName ??
        d.assignedTherapist?.name ??
        mockTherapist.name;
    final String locationTag = existingOrder?.addressLabel ?? d.addressLabel;

    return PkFlowScaffold(
      title: 'Ulasan',
      trailing: PkRoundIconButton(
        icon: Icons.headset_mic_rounded,
        iconColor: PkColors.teal,
        semanticLabel: 'Bantuan ulasan',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bantuan: 0812-0000-0000 (24 jam).')),
        ),
      ),
      footer: PkBottomCta(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PkPrimaryButton(
              label: 'Kirim Ulasan & Selesai',
              icon: Icons.arrow_forward_rounded,
              background: PkColors.teal,
              busy: _busy,
              onPressed: _busy ? null : _submit,
              semanticLabel: 'Kirim ulasan bintang $_rating dan selesai',
            ),
            const SizedBox(height: 6),
            Semantics(
              button: true,
              label: 'Lewati ulasan',
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _busy ? null : () => _finish(sent: false),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(
                    'Lewati Ulasan',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: PkColors.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      children: <Widget>[
        // ---- Kartu terapis ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: PkColors.mintSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 30,
                      color: PkColors.teal,
                    ),
                  ),
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: PkColors.teal,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      therapistName,
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PkColors.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const PkTagBadge(
                      label: 'Sertifikasi',
                      icon: Icons.workspace_premium_rounded,
                      background: Color(0xFFFCE7D6),
                      foreground: Color(0xFF6A2E0B),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${d.service.name} ${d.duration.minutes} Menit • $locationTag',
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 12.5,
                        color: Color(0xFF5F6A78),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- Rating ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: Column(
            children: <Widget>[
              const Text(
                'Bagaimana Pengalaman Anda?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: PkColors.inkTitle,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 1; i <= 5; i++) ...<Widget>[
                    Semantics(
                      button: true,
                      label: 'Bintang $i',
                      child: InkResponse(
                        onTap: () => setState(() => _rating = i),
                        radius: 26,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Icon(
                            i <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 36,
                            color: i <= _rating
                                ? const Color(0xFFF5A623)
                                : const Color(0xFFD8DCE8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF7FE7D6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.sentiment_very_satisfied_rounded,
                      size: 16,
                      color: Color(0xFF063D3B),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _mood[_rating - 1],
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF063D3B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- Tag yang disukai ----
        const PkSectionLabel('HAL YANG PALING DISUKAI'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final ({String label, IconData icon}) tag in _tags)
              _LikedChip(
                label: tag.label,
                icon: tag.icon,
                selected: _liked.contains(tag.label),
                onTap: () => setState(() {
                  if (_liked.contains(tag.label)) {
                    _liked.remove(tag.label);
                  } else {
                    _liked.add(tag.label);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),

        // ---- Catatan ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.edit_note_rounded,
                    size: 17,
                    color: PkColors.teal,
                  ),
                  const SizedBox(width: 5),
                  const Expanded(
                    child: Text(
                      'Apresiasi Pribadi (Opsional)',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: PkColors.ink,
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _note,
                    builder: (_, TextEditingValue v, _) => Text(
                      '${v.text.characters.length}/140',
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 11.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F1FB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: _note,
                  maxLines: 3,
                  maxLength: 140,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13,
                    height: 1.4,
                    color: PkColors.ink,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText:
                        'Tulis apresiasi atau catatan hangat untuk '
                        '$therapistName & tim pendamping...',
                    hintStyle: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12.5,
                      height: 1.4,
                      color: Color(0xFF6B7484),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LikedChip extends StatelessWidget {
  const _LikedChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFF7FE7D6)
                  : const Color(0xFFEEEEFC),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected
                    ? const Color(0xFF4FCDBA)
                    : const Color(0xFFE3E3F5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? const Color(0xFF063D3B)
                      : const Color(0xFF4B5563),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? const Color(0xFF063D3B)
                        : const Color(0xFF313847),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
