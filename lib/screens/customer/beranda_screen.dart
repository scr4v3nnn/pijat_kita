import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/app_role.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_bottom_nav.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_illustrations.dart';
import '../../widgets/pk_logo.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_history_tab.dart';
import 'customer_orders_tab.dart';
import 'customer_profile_tab.dart';
import 'customer_sheets.dart';
import 'lacak_screen.dart';
import 'pilih_layanan_screen.dart';

/// 04 — Beranda pelanggan (shell 4 tab: Beranda · Pesanan · Riwayat · Profil).
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key, this.role = AppRole.pelanggan});

  final AppRole role;

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    CustomerStore.instance.ensureLoaded();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _startBooking() async {
    final BookingDraft draft = CustomerStore.instance
        .createDraftFromPreferences();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PilihLayananScreen(draft: draft),
      ),
    );
    if (!mounted) return;
  }

  void _openActiveOrder(CustomerOrder order) {
    final BookingDraft draft = CustomerStore.instance.createReorderDraft(order)
      ..orderId = order.id
      ..assignedTherapist = order.therapistInfo;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LacakScreen(draft: draft, orderId: order.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PkColors.bg,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: <Widget>[
            _HomeTab(
              onStart: _startBooking,
              onOpenProfile: () => setState(() => _tab = 3),
              onOpenOrder: _openActiveOrder,
              onToast: _toast,
            ),
            CustomerOrdersTab(
              onStartBooking: _startBooking,
              onToast: _toast,
            ),
            CustomerHistoryTab(onStartBooking: _startBooking),
            CustomerProfileTab(role: widget.role, onToast: _toast),
          ],
        ),
      ),
      bottomNavigationBar: PkBottomNav(
        items: kCustomerNavItems,
        index: _tab,
        onTap: (int i) => setState(() => _tab = i),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.onStart,
    required this.onOpenProfile,
    required this.onOpenOrder,
    required this.onToast,
  });

  final VoidCallback onStart;
  final VoidCallback onOpenProfile;
  final ValueChanged<CustomerOrder> onOpenOrder;
  final void Function(String message) onToast;

  @override
  Widget build(BuildContext context) {
    final CustomerStore store = CustomerStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final CustomerAccount account = store.account;
        final SavedAddress primary = store.primaryAddress;
        final List<CustomerOrder> activeOrders = store.activeOrders;
        final bool voiceOn = store.settings.voiceNarration;
        final int unread = store.unreadNotificationCount;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // ---- App bar ----
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFFA9F2DF),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const PkLogoGlyph(
                      size: 26,
                      topColor: Color(0xFF0D7A6E),
                      bottomColor: PkColors.tealDeep,
                      accentColor: Color(0xFF0D7A6E),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Beranda',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: PkColors.inkTitle,
                    ),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    label: unread > 0
                        ? 'Notifikasi, $unread belum dibaca'
                        : 'Notifikasi',
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        PkIconAction(
                          onTap: () => showNotificationsSheet(context),
                          icon: Icons.notifications_none_rounded,
                        ),
                        if (unread > 0)
                          Positioned(
                            right: 7,
                            top: 7,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: PkColors.teal,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: PkColors.bg,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  PkProfileDot(onTap: onOpenProfile),
                ],
              ),
              const SizedBox(height: 12),

              // ---- Sapaan ----
              Row(
                children: <Widget>[
                  const Text(
                    'Selamat Datang,',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: PkColors.inkSoft,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PkChip(
                        label: 'Pelanggan Terverifikasi',
                        icon: Icons.verified_rounded,
                        background: PkColors.mintSoft2,
                        foreground: PkColors.tealDeep,
                        iconColor: PkColors.teal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: voiceOn
                        ? 'Panduan suara aktif, ketuk untuk menonaktifkan'
                        : 'Aktifkan panduan suara',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () async {
                        final bool next = !voiceOn;
                        await store.updateSettings(
                          store.settings.copyWith(voiceNarration: next),
                        );
                        onToast(
                          next
                              ? 'Panduan suara diaktifkan.'
                              : 'Panduan suara dinonaktifkan.',
                        );
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: voiceOn
                              ? PkColors.mintSoft2
                              : const Color(0xFFF1F0FA),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.record_voice_over_outlined,
                          size: 19,
                          color: voiceOn ? PkColors.teal : PkColors.inkTitle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Halo, ${account.name}',
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  letterSpacing: -0.4,
                  color: PkColors.ink,
                ),
              ),
              const SizedBox(height: 14),

              // ---- Lokasi layanan ----
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F3FB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.location_on_outlined,
                      size: 20,
                      color: PkColors.teal,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'LOKASI LAYANAN • ${primary.label.toUpperCase()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: PkColors.muted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            primary.addressShort,
                            style: const TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: PkColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Ubah lokasi layanan',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () async {
                          final SavedAddress? picked =
                              await showAddressPickerSheet(
                                context,
                                selectedLabel: primary.label,
                                persistAsPrimary: true,
                              );
                          if (picked != null) {
                            onToast(
                              'Lokasi layanan diubah ke ${picked.label}.',
                            );
                          }
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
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
                ),
              ),

              // ---- Banner pesanan aktif (muncul jika ada pesanan berjalan) ----
              if (activeOrders.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                _ActiveOrderBanner(
                  order: activeOrders.first,
                  onTap: () => onOpenOrder(activeOrders.first),
                ),
              ],
              const SizedBox(height: 14),

              // ---- Kartu inklusif ----
              PkCard(
                radius: 18,
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD8B5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.accessibility_new_rounded,
                        size: 26,
                        color: Color(0xFF5A3A16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '100% Inklusif & Aman',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF8A5B13),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Terapis disabilitas netra tersertifikasi resmi & '
                            'didampingi pengawas berdedikasi.',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 12.5,
                              height: 1.4,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---- Kartu layanan utama ----
              PkCard(
                radius: 20,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 152,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            const SpaRoomImage(),
                            Positioned(
                              left: 10,
                              bottom: 10,
                              right: 10,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xCC1F2937),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: 14,
                                        color: PkColors.mint,
                                      ),
                                      SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'Mitra Tersedia Dekat Anda (4 Menit)',
                                          style: TextStyle(
                                            fontFamily: PkTheme.fontFamily,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Butuh Relaksasi Hari Ini?',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              color: PkColors.ink,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.spa_rounded, size: 22, color: PkColors.teal),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pesan terapis pijat profesional langsung ke rumah atau '
                      'kantor Anda. Layanan higienis, aman, dan terstandarisasi.',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13,
                        height: 1.45,
                        fontWeight: FontWeight.w400,
                        color: PkColors.inkBody,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _InfoPill(
                          icon: Icons.timer_outlined,
                          iconColor: PkColors.teal,
                          label: '60-120 Menit',
                        ),
                        _InfoPill(
                          icon: Icons.verified_user_outlined,
                          iconColor: Color(0xFF8A5B13),
                          label: 'Protokol Steril',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PkPrimaryButton(
                      label: 'Pesan Sekarang',
                      icon: Icons.arrow_forward_rounded,
                      background: PkColors.teal,
                      onPressed: onStart,
                      semanticLabel: 'Pesan sekarang, mulai pilih layanan',
                    ),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        'Pembayaran fleksibel via E-Wallet, QRIS, & Tunai',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: PkColors.inkSoft,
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

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner({required this.order, required this.onTap});

  final CustomerOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PkCard(
      radius: 16,
      padding: const EdgeInsets.all(13),
      color: const Color(0xFFECFDF8),
      border: Border.all(color: PkColors.teal.withValues(alpha: 0.35)),
      onTap: onTap,
      semanticLabel:
          'Pesanan aktif ${order.serviceSummary}, ketuk untuk melacak',
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: PkColors.teal,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.two_wheeler_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'PESANAN AKTIF • ${order.status.badgeLabel}',
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: PkColors.tealDeep,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${order.serviceSummary} • ${order.therapistName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: PkColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 22,
            color: PkColors.teal,
          ),
        ],
      ),
    );
  }
}

/// Tombol ikon sederhana untuk app bar Beranda.
class PkIconAction extends StatelessWidget {
  const PkIconAction({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 24, color: const Color(0xFF374151)),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF0FA),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: PkColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
