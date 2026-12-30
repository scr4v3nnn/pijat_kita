import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/auth/auth_store.dart';
import '../../data/auth/auth_user.dart';
import '../../data/customer_store.dart';
import '../../data/therapist_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_bottom_nav.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 't_home_tab.dart';
import 't_jadwal_tab.dart';
import 't_layanan_berlangsung_screen.dart';
import 't_pendapatan_tab.dart';
import 't_pesanan_diterima_screen.dart';
import 't_pesanan_masuk_screen.dart';
import 't_tiba_di_lokasi_screen.dart';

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

  /// Dipanggil setelah alur pesanan selesai/ditolak — kembali ke Beranda.
  final VoidCallback onReturn;

  Future<void> _openIncoming(BuildContext context, String orderId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PesananMasukScreen(orderId: orderId),
      ),
    );
    onReturn();
  }

  Future<void> _createDemoOrder(BuildContext context) async {
    final CustomerOrder order = await TherapistStore.instance.createDemoOrder();
    if (!context.mounted) return;
    await _openIncoming(context, order.id);
  }

  Future<void> _resume(BuildContext context, CustomerOrder order) async {
    final Widget page = switch (order.status) {
      OrderStatus.arrived => TibaDiLokasiScreen(orderId: order.id),
      OrderStatus.inProgress => LayananBerlangsungScreen(orderId: order.id),
      _ => PesananDiterimaScreen(orderId: order.id),
    };
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    onReturn();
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
        final CustomerOrder? active = store.activeOrder;
        final List<CustomerOrder> pending = store.available
            ? store.pendingOrders
            : const <CustomerOrder>[];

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
              const SizedBox(height: 12),

              if (active != null) ...<Widget>[
                _ActiveOrderCard(
                  order: active,
                  onResume: () => _resume(context, active),
                ),
                const SizedBox(height: 16),
              ],

              if (!store.available) ...<Widget>[
                const PkChip(
                  label: 'SEDANG TIDAK MENERIMA PESANAN',
                  dot: true,
                  background: Color(0xFFEDEFF5),
                  foreground: PkColors.inkSoft,
                  dotColor: PkColors.inkSoft,
                ),
                const SizedBox(height: 12),
              ],

              if (pending.isNotEmpty) ...<Widget>[
                Text(
                  'Panggilan masuk (${pending.length})',
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PkColors.inkTitle,
                  ),
                ),
                const SizedBox(height: 8),
                for (final CustomerOrder order in pending) ...<Widget>[
                  _IncomingOrderCard(
                    order: order,
                    onTap: () => _openIncoming(context, order.id),
                  ),
                  const SizedBox(height: 10),
                ],
              ],

              if (active == null && pending.isEmpty)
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
                      Text(
                        store.available
                            ? 'Pesanan baru akan muncul di sini dan diumumkan '
                                  'lewat suara & getar.'
                            : 'Sakelar “Siap Menerima Pesanan” di Beranda '
                                  'sedang nonaktif. Aktifkan dulu untuk '
                                  'menerima pesanan.',
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 13.5,
                          height: 1.45,
                          color: PkColors.inkSoft,
                        ),
                      ),
                      if (store.available) ...<Widget>[
                        const SizedBox(height: 16),
                        PkPrimaryButton(
                          label: 'Uji Coba Panggilan Masuk',
                          icon: Icons.phone_in_talk_rounded,
                          iconLeading: true,
                          background: PkColors.teal,
                          height: 54,
                          onPressed: () => _createDemoOrder(context),
                          semanticLabel: 'Uji coba panggilan pesanan masuk',
                        ),
                      ],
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

class _IncomingOrderCard extends StatelessWidget {
  const _IncomingOrderCard({required this.order, required this.onTap});

  final CustomerOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          'Pesanan masuk ${order.serviceName} ${order.durationMinutes} menit',
      child: ExcludeSemantics(
        child: PkCard(
          radius: 16,
          padding: const EdgeInsets.all(14),
          onTap: onTap,
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PkColors.peachSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  size: 22,
                  color: Color(0xFF8A4B20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${order.serviceName} • ${order.durationMinutes} mnt',
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: PkColors.inkTitle,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${order.addressShort} • ${rupiah(order.price)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 12.5,
                        height: 1.35,
                        color: PkColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: PkColors.inkSoft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({required this.order, required this.onResume});

  final CustomerOrder order;
  final VoidCallback onResume;

  static String _label(OrderStatus status) => switch (status) {
    OrderStatus.onTheWay => 'DALAM PERJALANAN',
    OrderStatus.arrived => 'TIBA DI LOKASI',
    OrderStatus.inProgress => 'SESI BERLANGSUNG',
    OrderStatus.completed => 'SELESAI',
    OrderStatus.cancelled => 'DIBATALKAN',
    OrderStatus.waitingTherapist => 'MENUNGGU',
  };

  @override
  Widget build(BuildContext context) {
    return PkCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const PkChip(
                label: 'PESANAN AKTIF',
                dot: true,
                background: Color(0xFFD8F6EF),
                foreground: PkColors.teal,
                dotColor: PkColors.teal,
              ),
              const Spacer(),
              Text(
                _label(order.status),
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                  color: PkColors.inkSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${order.serviceName} • ${order.durationMinutes} Menit',
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PkColors.inkTitle,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${order.orderCode} • ${order.addressShort}',
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 12.5,
              height: 1.4,
              color: PkColors.inkSoft,
            ),
          ),
          const SizedBox(height: 14),
          PkPrimaryButton(
            label: 'Lanjutkan Layanan',
            icon: Icons.arrow_forward_rounded,
            iconLeading: true,
            background: PkColors.teal,
            height: 52,
            onPressed: onResume,
            semanticLabel: 'Lanjutkan layanan pesanan aktif',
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
