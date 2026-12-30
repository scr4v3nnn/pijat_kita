import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_sheets.dart';
import 'jadwal_screen.dart';

/// 08 — Preferensi terapis (langkah 4 dari 5).
class PreferensiTerapisScreen extends StatefulWidget {
  const PreferensiTerapisScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PreferensiTerapisScreen> createState() =>
      _PreferensiTerapisScreenState();
}

class _PreferensiTerapisScreenState extends State<PreferensiTerapisScreen> {
  late TherapistPreference _selected = widget.draft.preference;
  late final TextEditingController _notes = TextEditingController(
    text: widget.draft.notes,
  );

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _next() {
    widget.draft
      ..preference = _selected
      ..notes = _notes.text.trim()
      ..assignedTherapist = resolveTherapistForPreference(_selected.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JadwalScreen(draft: widget.draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TherapistInfo previewTherapist = resolveTherapistForPreference(
      _selected.id,
    );
    return PkFlowScaffold(
      title: 'Pilih Terapis',
      trailing: PkProfileDot(
        onTap: () => showQuickCustomerProfileSheet(context),
      ),
      footer: PkBottomCta(
        note: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.sync_rounded, size: 15, color: PkColors.teal),
            SizedBox(width: 6),
            Flexible(
              child: Text(
                'Preferensi dapat disesuaikan kembali nanti',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 12.5,
                  color: PkColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
        child: PkPrimaryButton(
          label: 'Simpan & Lanjutkan',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          onPressed: _next,
          semanticLabel: 'Simpan dan lanjutkan, preferensi ${_selected.title}',
        ),
      ),
      children: <Widget>[
        const PkStepHeader(step: 4, total: 5, label: 'Terapis'),
        const SizedBox(height: 16),

        // ---- Judul ----
        Semantics(
          header: true,
          child: const Text(
            'Preferensi Terapis',
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: PkColors.inkTitle,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pilih jenis kelamin terapis demi kenyamanan dan ketenangan sesi '
          'pijat Anda.',
          style: PkTheme.lead,
        ),
        const SizedBox(height: 18),

        // ---- Pilihan ----
        for (final TherapistPreference p
            in mockTherapistPreferences) ...<Widget>[
          PkSelectTile(
            icon: p.icon,
            iconBackground: const Color(0xFFE9ECF7),
            iconColor: PkColors.inkBody,
            title: p.title,
            subtitle: p.subtitle,
            badge: p.badge == null
                ? null
                : PkTagBadge(
                    label: p.badge!,
                    background: PkColors.teal,
                    foreground: Colors.white,
                  ),
            selected: p.id == _selected.id,
            onTap: () => setState(() => _selected = p),
          ),
          const SizedBox(height: 12),
        ],

        // ---- Catatan opsional ----
        PkCard(
          radius: 16,
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Row(
                children: <Widget>[
                  Icon(
                    Icons.edit_note_rounded,
                    size: 18,
                    color: PkColors.teal,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Catatan Khusus Terapis (Opsional)',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: PkColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: _notes,
                  maxLines: 2,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13,
                    color: PkColors.ink,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText:
                        'Contoh: Fokus area bahu & punggung, tekanan sedang',
                    hintStyle: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12.5,
                      color: PkColors.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ---- Jaminan ----
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFCFF3EF),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: PkColors.teal,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  size: 23,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Jaminan Profesional & Aman',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0B5F56),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Semua terapis netra telah terverifikasi kompetensi '
                      'teknis & etika profesi. Mitra siaga: '
                      '${previewTherapist.name} (★${previewTherapist.rating}).',
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13,
                        height: 1.4,
                        color: Color(0xFF244B49),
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
  }
}
