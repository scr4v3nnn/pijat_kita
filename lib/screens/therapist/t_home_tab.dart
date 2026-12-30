import 'package:flutter/material.dart';

import '../../data/therapist_store.dart';
import '../../models/therapist.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';

/// T02 — Beranda terapis (isi tab "Pijat").
class TherapistHomeTab extends StatefulWidget {
  const TherapistHomeTab({super.key});

  @override
  State<TherapistHomeTab> createState() => _TherapistHomeTabState();
}

class _TherapistHomeTabState extends State<TherapistHomeTab> {
  @override
  void initState() {
    super.initState();
    TherapistStore.instance.ensureLoaded();
  }

  Future<void> _toggle() async {
    final TherapistStore store = TherapistStore.instance;
    final bool next = !store.available;
    await store.setAvailable(next);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            next
                ? 'Anda siap menerima pesanan. Pesanan baru diumumkan lewat '
                      'suara & getar.'
                : 'Anda sedang tidak menerima pesanan.',
          ),
        ),
      );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TherapistStore.instance,
      builder: (BuildContext context, Widget? _) {
        final bool available = TherapistStore.instance.available;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ---- App bar ----
              Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F0FB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      size: 22,
                      color: PkColors.teal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Dashboard Terapis',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: PkColors.inkTitle,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Mode suara',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () =>
                          _toast('Mode suara aktif: pesanan dibacakan.'),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.hearing_rounded,
                          size: 24,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  PkProfileDot(onTap: () => _toast('Profil terapis.')),
                ],
              ),
              const SizedBox(height: 12),

              // ---- Chip status ----
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  const PkChip(
                    label: 'STATUS KERJA TERAPIS',
                    dot: true,
                    background: Color(0xFFFBDDAF),
                    foreground: Color(0xFF6F4D16),
                    dotColor: Color(0xFF6F4D16),
                  ),
                  const PkChip(
                    label: 'Mode Suara Aktif',
                    icon: Icons.volume_up_rounded,
                    background: Color(0xFFE7EAFC),
                    foreground: PkColors.inkTitle,
                    iconColor: PkColors.teal,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Semantics(
                header: true,
                child: const Text(
                  'Beranda',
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
              const SizedBox(height: 6),
              const Text(
                'Sentuh sakelar untuk mulai menerima panggilan pelanggan.',
                style: PkTheme.lead,
              ),
              const SizedBox(height: 16),

              // ---- Kartu ketersediaan ----
              PkCard(
                radius: 20,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Siap Menerima\nPesanan',
                                style: TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 20.5,
                                  fontWeight: FontWeight.w800,
                                  height: 1.25,
                                  color: PkColors.inkTitle,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: <Widget>[
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: available
                                          ? PkColors.teal
                                          : PkColors.faint,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    available ? 'Aktif' : 'Nonaktif',
                                    style: TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: available
                                          ? PkColors.teal
                                          : PkColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _PowerSwitch(value: available, onChanged: _toggle),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: PkColors.lavenderPanel,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFFDCE8F2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.vibration_rounded,
                              size: 21,
                              color: PkColors.teal,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Aplikasi akan mengumumkan pesanan baru lewat '
                              'suara & getar.',
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 13.5,
                                height: 1.4,
                                color: Color(0xFF303747),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 18,
                          color: PkColors.amberInk,
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'Sensor Sentuh Penuh',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: PkColors.inkSoft,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9ECFB),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Standar Aksesibilitas',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: PkColors.inkTitle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---- Kartu pendamping siaga ----
              PkCard(
                radius: 18,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFCE1BA),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.support_agent_rounded,
                            size: 22,
                            color: PkColors.amberInk,
                          ),
                        ),
                        Positioned(
                          right: -1,
                          bottom: -1,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFF12A16D),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          PkSectionLabel('PENDAMPING SIAGA'),
                          SizedBox(height: 3),
                          Text(
                            'Mas Hendra (~300m)',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: PkColors.inkTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Telepon pendamping siaga',
                      child: Material(
                        color: const Color(0xFFE9ECFC),
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () =>
                              _toast('Menghubungi ${mockCompanion.name}…'),
                          child: const SizedBox(
                            width: 42,
                            height: 42,
                            child: Icon(
                              Icons.call_outlined,
                              size: 20,
                              color: PkColors.teal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Sakelar besar bergaya desain: thumb bulat berisi ikon daya.
class _PowerSwitch extends StatelessWidget {
  const _PowerSwitch({required this.value, required this.onChanged});

  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: 'Sakelar siap menerima pesanan',
      child: GestureDetector(
        onTap: onChanged,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 66,
          height: 40,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? PkColors.teal : const Color(0xFFCBD2E1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.power_settings_new_rounded,
                size: 19,
                color: value ? PkColors.teal : const Color(0xFF8A94A6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
