import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../data/therapist_store.dart';
import '../../models/booking.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';

/// T11 — Dompet pendapatan (isi tab "Saldo"), dihitung dari sesi yang selesai.
class TherapistEarningsTab extends StatelessWidget {
  const TherapistEarningsTab({super.key});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        CustomerStore.instance,
        TherapistStore.instance,
      ]),
      builder: (BuildContext context, Widget? _) {
        final TherapistStore store = TherapistStore.instance;
        final int gross = store.todayGross;
        final int therapistShare = store.todayTherapistShare;
        final int orgShare = store.todayOrgShare;
        final int sessions = store.todayEarnings.length;
        final double ratio = gross == 0 ? 0 : therapistShare / gross;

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
                      color: const Color(0xFFE5EAFF),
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
                      'Dompet Pendapatan',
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
                    label: 'Bantuan keuangan',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _toast(
                        context,
                        'Bantuan keuangan: 0812-0000-0000 (24 jam).',
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.support_agent_rounded,
                          size: 23,
                          color: Color(0xFF9C6407),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  PkProfileDot(onTap: () => _toast(context, 'Profil terapis.')),
                ],
              ),
              const SizedBox(height: 12),

              // ---- Chip laporan ----
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  PkChip(
                    label: 'LAPORAN KEUANGAN',
                    icon: Icons.receipt_long_rounded,
                    background: PkColors.peachSoft,
                    foreground: Color(0xFF5A3600),
                    iconColor: Color(0xFF5A3600),
                  ),
                  PkChip(
                    label: 'Hari Ini',
                    dot: true,
                    background: Color(0xFFD8F6EF),
                    foreground: PkColors.teal,
                    dotColor: PkColors.teal,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Semantics(
                header: true,
                child: const Text(
                  'Pendapatan',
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
                'Ringkasan penerimaan hasil sesi terapi.',
                style: PkTheme.lead,
              ),
              const SizedBox(height: 14),

              // ---- Ringkasan audio ----
              Semantics(
                button: true,
                label: 'Ketuk untuk memutar ringkasan audio pendapatan',
                child: Material(
                  color: const Color(0xFFE8ECFF),
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _toast(
                      context,
                      gross == 0
                          ? 'Belum ada pendapatan hari ini. Selesaikan sesi '
                                'pertama Anda.'
                          : 'Total hari ini ${rupiahSpace(gross)}. Bagian '
                                'Anda ${rupiahSpace(therapistShare)}, bagian '
                                'organisasi ${rupiahSpace(orgShare)}.',
                    ),
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(12, 10, 12, 10),
                      child: Row(
                        children: <Widget>[
                          _AudioBadge(),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ketuk untuk putar ringkasan audio',
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: PkColors.inkTitle,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.play_circle_outline_rounded,
                            size: 24,
                            color: Color(0xFF6F7485),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ---- Kartu saldo ----
              PkCard(
                radius: 20,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Total Saldo Hari Ini',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: PkColors.inkSoft,
                            ),
                          ),
                        ),
                        PkTagBadge(
                          label: 'Terverifikasi Sistem',
                          icon: Icons.check_circle_rounded,
                          background: const Color(0xFFD8F6EF),
                          foreground: PkColors.teal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      rupiahSpace(gross),
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: PkColors.inkTitle,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFFFE1C5),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          PkColors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      children: <Widget>[
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 15,
                          color: PkColors.inkSoft,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Rincian Pembagian Hasil',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: PkColors.inkTitle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              _ShareRow(
                icon: Icons.account_balance_wallet_rounded,
                iconBackground: PkColors.peachSoft,
                iconColor: const Color(0xFF5A3600),
                title: 'Bagian Anda',
                subtitle:
                    'Porsi Terapis (${TherapistStore.therapistPercent}%) • '
                    '$sessions sesi selesai',
                amount: rupiahSpace(therapistShare),
                amountColor: PkColors.teal,
                note: 'Masuk Dompet',
                noteColor: PkColors.teal,
              ),
              const SizedBox(height: 12),
              _ShareRow(
                icon: Icons.business_rounded,
                iconBackground: const Color(0xFFE5EAFF),
                iconColor: PkColors.inkTitle,
                title: 'Bagian Organisasi',
                subtitle: '${TherapistStore.orgPercent}% - Subsidi Transport',
                amount: rupiahSpace(orgShare),
                amountColor: PkColors.inkTitle,
                note: 'Operasional',
                noteColor: PkColors.inkSoft,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AudioBadge extends StatelessWidget {
  const _AudioBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Color(0xFF9A5A00),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.volume_up_rounded, size: 19, color: Colors.white),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
    required this.note,
    required this.noteColor,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;
  final String note;
  final Color noteColor;

  @override
  Widget build(BuildContext context) {
    return PkCard(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: PkColors.inkTitle,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: PkColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                amount,
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: amountColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                note,
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: noteColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
