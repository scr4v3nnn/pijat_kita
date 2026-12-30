import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_sheets.dart';
import 'lacak_screen.dart';
import 'ulasan_screen.dart';

/// Tab 1 Pelanggan — Pesanan Aktif (tersinkron dengan database lokal).
class CustomerOrdersTab extends StatelessWidget {
  const CustomerOrdersTab({
    super.key,
    required this.onStartBooking,
    required this.onToast,
  });

  final VoidCallback onStartBooking;
  final void Function(String message) onToast;

  Future<void> _confirmCancel(BuildContext context, CustomerOrder order) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: PkColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Batalkan Pesanan?',
          style: TextStyle(
            fontFamily: PkTheme.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: PkColors.ink,
          ),
        ),
        content: Text(
          'Pesanan ${order.orderCode} (${order.serviceSummary}) akan dibatalkan '
          'dan dipindahkan ke tab Riwayat.',
          style: const TextStyle(
            fontFamily: PkTheme.fontFamily,
            fontSize: 13.5,
            height: 1.45,
            color: PkColors.inkSoft,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Kembali',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontWeight: FontWeight.w600,
                color: PkColors.inkSoft,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Ya, Batalkan',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontWeight: FontWeight.w700,
                color: PkColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await CustomerStore.instance.updateOrderStatus(
      order.id,
      OrderStatus.cancelled,
    );
    onToast('Pesanan ${order.orderCode} dibatalkan.');
  }

  void _openTracking(BuildContext context, CustomerOrder order) {
    final BookingDraft draft = CustomerStore.instance.createReorderDraft(order)
      ..orderId = order.id
      ..assignedTherapist = order.therapistInfo;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LacakScreen(draft: draft, orderId: order.id),
      ),
    );
  }

  void _openReview(BuildContext context, CustomerOrder order) {
    final BookingDraft draft = CustomerStore.instance.createReorderDraft(order)
      ..orderId = order.id
      ..assignedTherapist = order.therapistInfo;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UlasanScreen(draft: draft, orderId: order.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CustomerStore store = CustomerStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final List<CustomerOrder> active = store.activeOrders;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: PkColors.ink,
                      ),
                    ),
                  ),
                  if (active.isNotEmpty)
                    PkChip(
                      label: '${active.length} AKTIF',
                      dot: true,
                      background: PkColors.mintSoft2,
                      foreground: PkColors.tealDeep,
                      dotColor: PkColors.teal,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Pantau posisi terapis, pendamping resmi, dan PIN tiba secara langsung.',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13,
                  height: 1.4,
                  color: PkColors.inkSoft,
                ),
              ),
              const SizedBox(height: 16),
              if (active.isEmpty)
                PkCard(
                  radius: 18,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: PkColors.mintSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          size: 24,
                          color: PkColors.teal,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Belum ada pesanan aktif. Mulai dari Beranda untuk '
                        'memesan terapis.',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 14,
                          height: 1.5,
                          color: PkColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PkPrimaryButton(
                        label: 'Pesan Terapis Sekarang',
                        icon: Icons.arrow_forward_rounded,
                        background: PkColors.teal,
                        height: 50,
                        onPressed: onStartBooking,
                      ),
                    ],
                  ),
                )
              else
                for (final CustomerOrder order in active) ...<Widget>[
                  _ActiveOrderCard(
                    order: order,
                    onTrack: () => _openTracking(context, order),
                    onReview: () => _openReview(context, order),
                    onDetail: () => showOrderDetailSheet(context, order),
                    onCancel: () => _confirmCancel(context, order),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({
    required this.order,
    required this.onTrack,
    required this.onReview,
    required this.onDetail,
    required this.onCancel,
  });

  final CustomerOrder order;
  final VoidCallback onTrack;
  final VoidCallback onReview;
  final VoidCallback onDetail;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return PkCard(
      radius: 18,
      padding: const EdgeInsets.all(15),
      border: Border.all(color: PkColors.teal.withValues(alpha: 0.25)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              PkTagBadge(
                label: order.status.badgeLabel,
                background: order.status.bgColor,
                foreground: order.status.fgColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order.orderCode,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PkColors.muted,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onDetail,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(
                    'Detail',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: PkColors.teal,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.serviceSummary,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: PkColors.inkTitle,
                  ),
                ),
              ),
              Text(
                rupiah(order.price),
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: PkColors.teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              const Icon(
                Icons.schedule_rounded,
                size: 14,
                color: PkColors.muted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${order.scheduleSummary} • ${order.paymentDisplay}',
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12.5,
                    color: PkColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: PkColors.teal,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${order.addressLabel}, ${order.addressShort}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12.5,
                    color: PkColors.inkBody,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6FC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: PkColors.mintSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 19,
                    color: PkColors.teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        order.therapistName,
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: PkColors.ink,
                        ),
                      ),
                      Text(
                        'Pendamping: ${order.companionName} • ${order.plate}',
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 11.5,
                          color: PkColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'PIN ${order.pin}',
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF8A4B0F),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: PkPrimaryButton(
                  label: 'Lacak Pesanan',
                  icon: Icons.my_location_rounded,
                  iconLeading: true,
                  background: PkColors.teal,
                  height: 46,
                  radius: 12,
                  elevated: false,
                  onPressed: onTrack,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  onPressed: onReview,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PkColors.teal,
                    side: const BorderSide(color: PkColors.teal),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: const Text(
                    'Ulas',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                foregroundColor: PkColors.danger,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                minimumSize: const Size(0, 32),
              ),
              child: const Text(
                'Batalkan Pesanan',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
