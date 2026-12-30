import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_sheets.dart';
import 'pilih_layanan_screen.dart';
import 'ulasan_screen.dart';

/// Tab 2 Pelanggan — Riwayat Sesi Pijat & Ulasan (tersimpan di database lokal).
class CustomerHistoryTab extends StatefulWidget {
  const CustomerHistoryTab({super.key, required this.onStartBooking});

  final VoidCallback onStartBooking;

  @override
  State<CustomerHistoryTab> createState() => _CustomerHistoryTabState();
}

class _CustomerHistoryTabState extends State<CustomerHistoryTab> {
  String _filter = 'semua'; // 'semua' | 'selesai' | 'dibatalkan'

  void _reorder(BuildContext context, CustomerOrder order) {
    final BookingDraft draft = CustomerStore.instance.createReorderDraft(order);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PilihLayananScreen(draft: draft)),
    );
  }

  void _writeReview(BuildContext context, CustomerOrder order) {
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
        final List<CustomerOrder> allHistory = store.historyOrders;
        final List<CustomerOrder> filtered = allHistory.where((
          CustomerOrder o,
        ) {
          if (_filter == 'selesai') return o.status == OrderStatus.completed;
          if (_filter == 'dibatalkan') return o.status == OrderStatus.cancelled;
          return true;
        }).toList();

        final int completedCount = store.completedOrders.length;
        final int totalSpent = store.completedOrders.fold<int>(
          0,
          (int sum, CustomerOrder o) => sum + o.price,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Riwayat',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: PkColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Riwayat sesi pijat Anda yang telah selesai atau dibatalkan.',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13,
                  height: 1.4,
                  color: PkColors.inkSoft,
                ),
              ),
              const SizedBox(height: 14),

              if (allHistory.isNotEmpty) ...<Widget>[
                // ---- Ringkasan statistik ----
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4F3EF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatColumn(
                          label: 'SESI SELESAI',
                          value: '$completedCount Sesi',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: PkColors.teal.withValues(alpha: 0.2),
                      ),
                      Expanded(
                        child: _StatColumn(
                          label: 'TOTAL TRANSAKSI',
                          value: rupiah(totalSpent),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ---- Filter ----
                Row(
                  children: <Widget>[
                    _FilterPill(
                      label: 'Semua (${allHistory.length})',
                      selected: _filter == 'semua',
                      onTap: () => setState(() => _filter = 'semua'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Selesai',
                      selected: _filter == 'selesai',
                      onTap: () => setState(() => _filter = 'selesai'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Dibatalkan',
                      selected: _filter == 'dibatalkan',
                      onTap: () => setState(() => _filter = 'dibatalkan'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],

              if (filtered.isEmpty)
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
                          color: const Color(0xFFEEF0FA),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.history_rounded,
                          size: 24,
                          color: PkColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        allHistory.isEmpty
                            ? 'Riwayat sesi pijat Anda akan muncul di sini '
                                  'setelah pesanan selesai.'
                            : 'Tidak ada pesanan pada kategori ini.',
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 14,
                          height: 1.5,
                          color: PkColors.inkSoft,
                        ),
                      ),
                      if (allHistory.isEmpty) ...<Widget>[
                        const SizedBox(height: 16),
                        PkSoftButton(
                          label: 'Mulai Pesan Pertama',
                          icon: Icons.spa_rounded,
                          height: 48,
                          onPressed: widget.onStartBooking,
                        ),
                      ],
                    ],
                  ),
                )
              else
                for (final CustomerOrder order in filtered) ...<Widget>[
                  _HistoryOrderCard(
                    order: order,
                    onDetail: () => showOrderDetailSheet(context, order),
                    onReorder: () => _reorder(context, order),
                    onReview:
                        order.status == OrderStatus.completed &&
                            order.review == null
                        ? () => _writeReview(context, order)
                        : null,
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

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: PkColors.tealDeep,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PkColors.inkTitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? PkColors.teal : PkColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? PkColors.teal : PkColors.hairline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: PkTheme.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : PkColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _HistoryOrderCard extends StatelessWidget {
  const _HistoryOrderCard({
    required this.order,
    required this.onDetail,
    required this.onReorder,
    this.onReview,
  });

  final CustomerOrder order;
  final VoidCallback onDetail;
  final VoidCallback onReorder;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    return PkCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      onTap: onDetail,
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
                  formatOrderDateTime(order.createdAt),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 11,
                    color: PkColors.muted,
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
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: PkColors.inkTitle,
                  ),
                ),
              ),
              Text(
                rupiah(order.price),
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: PkColors.teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Terapis: ${order.therapistName} • ${order.addressLabel}',
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 12.5,
              color: PkColors.inkSoft,
            ),
          ),
          if (order.review != null) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF3FBF9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: Color(0xFFF5A623),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${order.review!.rating}.0',
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: PkColors.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.review!.comment.isNotEmpty
                          ? order.review!.comment
                          : order.review!.likedTags.join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 12,
                        color: PkColors.inkBody,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: onReorder,
                    icon: const Icon(Icons.replay_rounded, size: 16),
                    label: const Text(
                      'Pesan Lagi',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PkColors.teal,
                      side: const BorderSide(color: PkColors.teal),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
              ),
              if (onReview != null) ...<Widget>[
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: onReview,
                      icon: const Icon(Icons.star_outline_rounded, size: 16),
                      label: const Text(
                        'Beri Ulasan',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PkColors.teal,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
