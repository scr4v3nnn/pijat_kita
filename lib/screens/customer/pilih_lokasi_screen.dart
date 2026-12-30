import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_illustrations.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_sheets.dart';
import 'preferensi_terapis_screen.dart';

/// 07 — Tentukan lokasi layanan (langkah 3 dari 5).
class PilihLokasiScreen extends StatefulWidget {
  const PilihLokasiScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PilihLokasiScreen> createState() => _PilihLokasiScreenState();
}

class _PilihLokasiScreenState extends State<PilihLokasiScreen> {
  int _gpsAccuracy = 3;
  bool _highContrastMap = CustomerStore.instance.settings.highContrastMap;

  void _next() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PreferensiTerapisScreen(draft: widget.draft),
      ),
    );
  }

  Future<void> _pickAddress() async {
    final SavedAddress? picked = await showAddressPickerSheet(
      context,
      selectedLabel: widget.draft.addressLabel,
      persistAsPrimary: false,
    );
    if (picked == null || !mounted) return;
    setState(() {
      widget.draft
        ..addressLabel = picked.label
        ..addressShort = picked.addressShort
        ..addressFull = picked.addressFull
        ..addressNote = picked.note;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Alamat layanan diubah ke ${picked.label}.')),
      );
  }

  void _refreshGps() {
    setState(() => _gpsAccuracy = _gpsAccuracy == 3 ? 2 : 3);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Lokasi GPS diperbarui (akurasi ±${_gpsAccuracy}m).'),
        ),
      );
  }

  Future<void> _toggleMapLayer() async {
    final bool next = !_highContrastMap;
    setState(() => _highContrastMap = next);
    await CustomerStore.instance.updateSettings(
      CustomerStore.instance.settings.copyWith(highContrastMap: next),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            next
                ? 'Lapisan peta: Kontras Tinggi (ramah low-vision).'
                : 'Lapisan peta: Standar.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final BookingDraft d = widget.draft;
    return PkFlowScaffold(
      title: 'Lokasi Layanan',
      trailing: PkProfileDot(
        onTap: () => showQuickCustomerProfileSheet(context),
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Konfirmasi Lokasi',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          onPressed: _next,
          semanticLabel: 'Konfirmasi lokasi ${d.addressLabel}',
        ),
      ),
      children: <Widget>[
        const PkStepHeader(step: 3, total: 5, label: 'Lokasi'),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: const Text(
            'Tentukan Lokasi',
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
          'Terapis didampingi petugas tiba di alamat Anda.',
          style: PkTheme.lead,
        ),
        const SizedBox(height: 16),

        // ---- Peta ----
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 208,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ColorFiltered(
                  colorFilter: _highContrastMap
                      ? const ColorFilter.matrix(<double>[
                          1.2,
                          0,
                          0,
                          0,
                          -20,
                          0,
                          1.2,
                          0,
                          0,
                          -20,
                          0,
                          0,
                          1.2,
                          0,
                          -20,
                          0,
                          0,
                          0,
                          1,
                          0,
                        ])
                      : const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.dst,
                        ),
                  child: const PkMapCanvas(),
                ),
                // Ripple lokasi
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F2937),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.my_location_rounded,
                              size: 12,
                              color: Color(0xFF5EEAD4),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Lokasi Anda saat ini',
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF8FAFC),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      _Ripple(),
                    ],
                  ),
                ),
                // Badge GPS
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'GPS Akurasi Tinggi (±${_gpsAccuracy}m)',
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: PkColors.muted,
                      ),
                    ),
                  ),
                ),
                // Kontrol kanan
                Positioned(
                  right: 12,
                  top: 12,
                  child: Column(
                    children: <Widget>[
                      _MapButton(
                        icon: Icons.near_me_rounded,
                        color: PkColors.teal,
                        semanticLabel: 'Perbarui titik GPS',
                        onTap: _refreshGps,
                      ),
                      const SizedBox(height: 8),
                      _MapButton(
                        icon: Icons.layers_outlined,
                        color: _highContrastMap
                            ? PkColors.teal
                            : PkColors.inkTitle,
                        semanticLabel: 'Ubah lapisan peta',
                        onTap: _toggleMapLayer,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ---- Kartu alamat ----
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: PkColors.teal,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: PkSectionLabel(
                            'ALAMAT LAYANAN',
                            color: PkColors.teal,
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: 'Ubah alamat layanan',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: _pickAddress,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCE7FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Ubah',
                                style: TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: PkColors.teal,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d.addressLabel,
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: PkColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d.addressFull,
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 12.5,
                        height: 1.4,
                        color: PkColors.inkBody,
                      ),
                    ),
                    if (d.addressNote.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.edit_note_rounded,
                            size: 15,
                            color: Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: const TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 12,
                                  height: 1.35,
                                  color: PkColors.inkBody,
                                ),
                                children: <InlineSpan>[
                                  const TextSpan(
                                    text: 'Patokan: ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(text: d.addressNote),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- Kartu pendamping ----
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8EEFF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: PkColors.teal,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Didampingi Pendamping Resmi',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: PkColors.ink,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Mitra Dinsos terlatih demi keamanan & kenyamanan Anda.',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 12,
                        height: 1.35,
                        color: PkColors.inkSoft,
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

class _Ripple extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          _circle(84, const Color(0x3399F6E4)),
          _circle(58, const Color(0x665EEAD4)),
          _circle(34, const Color(0xAA2DD4BF)),
          _circle(16, PkColors.teal),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.semanticLabel,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 17, color: color),
          ),
        ),
      ),
    );
  }
}
