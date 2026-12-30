import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_illustrations.dart';
import '../../widgets/pk_widgets.dart';
import 'ulasan_screen.dart';

/// 11 — Lacak pesanan (tersambung live ke database pesanan pelanggan).
class LacakScreen extends StatefulWidget {
  const LacakScreen({super.key, required this.draft, this.orderId});

  final BookingDraft draft;
  final String? orderId;

  @override
  State<LacakScreen> createState() => _LacakScreenState();
}

class _LacakScreenState extends State<LacakScreen> {
  String? get _effectiveOrderId => widget.orderId ?? widget.draft.orderId;

  Future<void> _advanceStatus(CustomerOrder order) async {
    final OrderStatus? next = switch (order.status) {
      OrderStatus.waitingTherapist => OrderStatus.onTheWay,
      OrderStatus.onTheWay => OrderStatus.arrived,
      OrderStatus.arrived => OrderStatus.inProgress,
      OrderStatus.inProgress => null,
      OrderStatus.completed => null,
      OrderStatus.cancelled => null,
    };
    if (next == null) return;
    await CustomerStore.instance.updateOrderStatus(order.id, next);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Status diperbarui: ${next.headline}.')));
  }

  void _copyPin(String pin) {
    Clipboard.setData(ClipboardData(text: pin));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('PIN tiba $pin berhasil disalin.')));
  }

  void _showCompanionContact(TherapistInfo t) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PkColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD5DBE7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Hubungi ${t.companion}',
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: PkColors.inkTitle,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pendamping resmi Dinsos untuk ${t.name} • Armada ${t.plate}',
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13,
                  color: PkColors.inkSoft,
                ),
              ),
              const SizedBox(height: 16),
              PkPrimaryButton(
                label: 'Telepon Pendamping (0812-9876-5432)',
                icon: Icons.call_rounded,
                iconLeading: true,
                background: PkColors.teal,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Menghubungi ${t.companion} via telepon…'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              PkSoftButton(
                label: 'Kirim Pesan WhatsApp',
                icon: Icons.chat_rounded,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Membuka WhatsApp ${t.companion}…'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CustomerStore.instance,
      builder: (BuildContext context, Widget? _) {
        final CustomerOrder? liveOrder = CustomerStore.instance.findOrderById(
          _effectiveOrderId,
        );
        final TherapistInfo t =
            liveOrder?.therapistInfo ??
            widget.draft.assignedTherapist ??
            mockTherapist;
        final OrderStatus status = liveOrder?.status ?? OrderStatus.onTheWay;
        final String destinationLabel =
            liveOrder?.addressLabel ?? widget.draft.addressLabel;
        final bool canSimulateNext =
            liveOrder != null &&
            (status == OrderStatus.onTheWay || status == OrderStatus.arrived);

        return PkFlowScaffold(
          title: 'Lacak Pesanan',
          trailing: PkRoundIconButton(
            icon: Icons.headset_mic_rounded,
            iconColor: PkColors.teal,
            semanticLabel: 'Hubungi pusat layanan',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Menghubungi pusat layanan…')),
            ),
          ),
          footer: PkBottomCta(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PkPrimaryButton(
                  label: 'Beri Ulasan Terapis',
                  icon: Icons.arrow_forward_rounded,
                  background: PkColors.teal,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => UlasanScreen(
                        draft: widget.draft,
                        orderId: _effectiveOrderId,
                      ),
                    ),
                  ),
                  semanticLabel: 'Beri ulasan untuk terapis',
                ),
                const SizedBox(height: 10),
                Semantics(
                  button: true,
                  label: 'Butuh bantuan cepat, hubungi pusat layanan',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Pusat Layanan: 0812-0000-0000 (24 jam).',
                        ),
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.support_agent_rounded,
                            size: 15,
                            color: Color(0xFFC94A4A),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Butuh Bantuan Cepat? ',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF6A6378),
                            ),
                          ),
                          Text(
                            'Hubungi Pusat Layanan',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4D4564),
                              decoration: TextDecoration.underline,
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
          children: <Widget>[
            // ---- Peta + status ----
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 184,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    const PkMapCanvas(route: true),
                    Align(
                      alignment: status == OrderStatus.onTheWay
                          ? const Alignment(0.42, -0.05)
                          : const Alignment(-0.28, -0.3),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: PkColors.teal,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.85),
                            width: 2.5,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: PkColors.teal.withValues(alpha: 0.35),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Icon(
                          status == OrderStatus.onTheWay
                              ? Icons.two_wheeler_rounded
                              : Icons.spa_rounded,
                          size: 21,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // ETA
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x1A111827),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.timer_rounded,
                              size: 14,
                              color: PkColors.teal,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              status == OrderStatus.onTheWay
                                  ? '${t.etaMinutes} MENIT TIBA'
                                  : status.badgeLabel,
                              style: const TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: PkColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // GPS
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _Dot(),
                            SizedBox(width: 5),
                            Text(
                              'GPS AKTIF',
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F3B3A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Tujuan
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: Color(0xFFC94A4A),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Tujuan: $destinationLabel',
                              style: const TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: PkColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ---- Status perjalanan ----
            PkCard(
              radius: 16,
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const _Dot(),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          status.bannerLabel,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: PkColors.teal,
                          ),
                        ),
                      ),
                      if (liveOrder != null)
                        Text(
                          liveOrder.orderCode,
                          style: const TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: PkColors.muted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    status.headline,
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      color: PkColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${t.name} (Terapis Netra Resmi) didampingi ${t.companion} '
                    '(Pendamping Dinsos).',
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13.5,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: PkColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _TrackingProgressBar(stepIndex: status.stepIndex),
                  if (canSimulateNext) ...<Widget>[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => _advanceStatus(liveOrder),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: PkColors.mintSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.update_rounded,
                                size: 13,
                                color: PkColors.tealDeep,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                status == OrderStatus.onTheWay
                                    ? 'Tandai Sudah Tiba'
                                    : 'Mulai Sesi Pijat',
                                style: const TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: PkColors.tealDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),

            // ---- Kartu terapis ----
            PkCard(
              radius: 16,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: PkColors.mintSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 26,
                          color: PkColors.teal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    t.name,
                                    style: const TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: PkColors.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: Color(0xFFD98C22),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  t.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontFamily: PkTheme.fontFamily,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB56A14),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            const PkTagBadge(
                              label: 'Terverifikasi',
                              icon: Icons.verified_rounded,
                              background: Color(0xFFDDF7F1),
                              foreground: Color(0xFF007D70),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              t.certification,
                              style: const TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 12,
                                height: 1.35,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      PkRoundIconButton(
                        icon: Icons.call_rounded,
                        iconColor: PkColors.teal,
                        background: PkColors.mintSoft,
                        size: 40,
                        semanticLabel: 'Hubungi pendamping',
                        onPressed: () => _showCompanionContact(t),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.accessibility_new_rounded,
                          iconColor: PkColors.teal,
                          label: 'PENDAMPING DINSOS',
                          value: t.companion,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.two_wheeler_rounded,
                          iconColor: const Color(0xFFD98C22),
                          label: 'ARMADA MOTOR',
                          value: t.plate,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ---- PIN tiba ----
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _copyPin(t.pin),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE3BD),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.key_rounded,
                        size: 17,
                        color: Color(0xFF9A5B0B),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'PIN Tiba di Rumah',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2B2118),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Sebutkan ke pendamping saat tiba (ketuk untuk salin)',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontSize: 11,
                              color: Color(0xFF7A6A5C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        t.pin,
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: Color(0xFF8A4B0F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TrackingProgressBar extends StatelessWidget {
  const _TrackingProgressBar({required this.stepIndex});

  final int stepIndex;

  static const List<String> _labels = <String>[
    'Dikonfirmasi',
    'Perjalanan',
    'Tiba',
    'Sesi Pijat',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < _labels.length; i++) ...<Widget>[
          Expanded(
            child: Column(
              children: <Widget>[
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= stepIndex
                        ? PkColors.teal
                        : const Color(0xFFE4E7F3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _labels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 10,
                    fontWeight: i <= stepIndex
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: i <= stepIndex ? PkColors.tealDeep : PkColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (i != _labels.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: const BoxDecoration(
        color: Color(0xFF0A8A73),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F0F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: Color(0xFF6C6A78),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: PkColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
