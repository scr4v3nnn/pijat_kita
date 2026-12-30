import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/auth/auth_store.dart';
import '../../data/auth/auth_user.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_bottom_nav.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_home_tab.dart';
import 't_jadwal_tab.dart';
import 't_pendapatan_tab.dart';
import 't_pesanan_masuk_screen.dart';

const List<PkNavItem> kTherapistNavItems = <PkNavItem>[
  PkNavItem(
    label: 'Pijat',
    icon: Icons.spa_outlined,
    activeIcon: Icons.spa_rounded,
  ),
  PkNavItem(
    label: 'Pesanan',
    icon: Icons.notifications_none_rounded,
    activeIcon: Icons.notifications_active_rounded,
  ),
  PkNavItem(
    label: 'Jadwal',
    icon: Icons.calendar_month_outlined,
    activeIcon: Icons.calendar_month_rounded,
  ),
  PkNavItem(
    label: 'Saldo',
    icon: Icons.account_balance_wallet_outlined,
    activeIcon: Icons.account_balance_wallet_rounded,
  ),
  PkNavItem(
    label: 'Akun',
    icon: Icons.account_circle_outlined,
    activeIcon: Icons.account_circle_rounded,
  ),
];

/// Rumah peran Mitra (terapis): 5 tab Pijat · Pesanan · Jadwal · Saldo · Akun.
class TherapistShell extends StatefulWidget {
  const TherapistShell({super.key});

  @override
  State<TherapistShell> createState() => _TherapistShellState();
}

class _TherapistShellState extends State<TherapistShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: <Widget>[
            const TherapistHomeTab(),
            _OrdersTab(onReturn: () => setState(() => _tab = 0)),
            const TherapistScheduleTab(),
            const TherapistEarningsTab(),
            const _AccountTab(),
          ],
        ),
      ),
      bottomNavigationBar: PkBottomNav(
        items: kTherapistNavItems,
        index: _tab,
        onTap: (int i) => setState(() => _tab = i),
      ),
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({required this.onReturn});

  /// Dipanggil setelah alur pesanan masuk selesai/ditolak — kembali ke Beranda.
  final VoidCallback onReturn;

  Future<void> _simulate(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const PesananMasukScreen()));
    onReturn();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Pesanan',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: PkColors.inkTitle,
                  ),
                ),
              ),
              PkProfileDot(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profil terapis.')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PkCard(
            radius: 18,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: PkColors.lavenderPanel,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    size: 24,
                    color: PkColors.teal,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Belum ada pesanan aktif',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PkColors.inkTitle,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pastikan sakelar “Siap Menerima Pesanan” di Beranda aktif. '
                  'Pesanan baru akan diumumkan lewat suara & getar.',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13.5,
                    height: 1.45,
                    color: PkColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 16),
                PkPrimaryButton(
                  label: 'Simulasikan Panggilan Masuk',
                  icon: Icons.phone_in_talk_rounded,
                  iconLeading: true,
                  background: PkColors.teal,
                  height: 54,
                  onPressed: () => _simulate(context),
                  semanticLabel: 'Simulasikan panggilan pesanan masuk',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountTab extends StatelessWidget {
  const _AccountTab();

  Future<void> _logout(BuildContext context) async {
    await AuthStore.instance.logout();
    if (!context.mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final AuthUser? user = AuthStore.instance.user;
    final String name = user?.name ?? 'Pak Slamet';
    final String roleLine = user == null
        ? 'Terapis Netra • BNSP'
        : (user.orgName.isEmpty
              ? 'Mitra Terapis • ${user.phonePretty}'
              : '${user.orgName} • ${user.phonePretty}');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Akun',
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: PkColors.inkTitle,
            ),
          ),
          const SizedBox(height: 14),
          PkCard(
            radius: 18,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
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
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            name,
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: PkColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            roleLine,
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: PkColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const PkChip(
                  label: 'MASUK SEBAGAI MITRA',
                  background: PkColors.indigoSoft2,
                  foreground: PkColors.indigoInk,
                ),
                const SizedBox(height: 16),
                const PkInfoPanel(
                  icon: Icons.info_outline_rounded,
                  text:
                      'Halaman akun lengkap (verifikasi sertifikat, rekening '
                      'pencairan, pengaturan aksesibilitas) menyusul di '
                      'iterasi berikutnya.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PkPrimaryButton(
            label: 'Keluar',
            icon: Icons.logout_rounded,
            iconLeading: true,
            background: PkColors.navyButton,
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
