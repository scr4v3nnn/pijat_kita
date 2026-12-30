import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'lacak_screen.dart';

/// 12 — Pembayaran (tersambung ke database pesanan pelanggan).
class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  static const Map<String, List<String>> _channels = <String, List<String>>{
    'ewallet': <String>['GoPay', 'OVO', 'ShopeePay', 'DANA'],
    'va': <String>['BCA', 'Mandiri', 'BRI', 'BNI'],
  };

  late PaymentMethod _selected = widget.draft.payment;
  late String? _channel =
      widget.draft.paymentChannel ??
      _defaultChannelFor(widget.draft.payment.id);
  bool _busy = false;

  String? _defaultChannelFor(String methodId) {
    final List<String>? list = _channels[methodId];
    return list == null || list.isEmpty ? null : list.first;
  }

  void _selectMethod(PaymentMethod method) {
    setState(() {
      _selected = method;
      _channel = _defaultChannelFor(method.id);
    });
  }

  Future<void> _pay() async {
    widget.draft
      ..payment = _selected
      ..paymentChannel = _channel;
    setState(() => _busy = true);
    final Future<CustomerOrder> saveFuture = CustomerStore.instance
        .createOrderFromDraft(widget.draft);
    await Future.wait<void>(<Future<void>>[
      saveFuture,
      Future<void>.delayed(const Duration(milliseconds: 700)),
    ]);
    final CustomerOrder savedOrder = await saveFuture;
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            LacakScreen(draft: widget.draft, orderId: savedOrder.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BookingDraft draft = widget.draft;
    final List<String>? subChannels = _channels[_selected.id];

    return PkFlowScaffold(
      title: 'Pembayaran',
      trailing: PkRoundIconButton(
        icon: Icons.headset_mic_rounded,
        iconColor: PkColors.teal,
        semanticLabel: 'Bantuan pembayaran',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bantuan: 0812-0000-0000 (24 jam).')),
        ),
      ),
      footer: PkBottomCta(
        child: PkPrimaryButton(
          label: 'Bayar Sekarang (${rupiah(draft.total)})',
          icon: Icons.arrow_forward_rounded,
          background: PkColors.teal,
          busy: _busy,
          onPressed: _busy ? null : _pay,
          semanticLabel:
              'Bayar sekarang ${rupiah(draft.total)} dengan ${_selected.title}',
        ),
      ),
      children: <Widget>[
        // ---- Ringkasan tagihan ----
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Total Tagihan',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: PkColors.inkSoft,
                      ),
                    ),
                  ),
                  PkTagBadge(
                    label: 'Sesi ${draft.duration.minutes} Menit',
                    background: const Color(0xFFD5F5EE),
                    foreground: PkColors.tealDeep,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                rupiah(draft.total),
                style: const TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: PkColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih cara pembayaran yang nyaman untuk Anda',
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 13,
                  color: PkColors.inkBody,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- Metode pembayaran ----
        for (final PaymentMethod m in mockPaymentMethods) ...<Widget>[
          PkSelectTile(
            icon: m.icon,
            iconBackground: const Color(0xFFEEF0FA),
            iconColor: PkColors.inkSoft,
            title: m.title,
            subtitle: m.channels,
            note: m.note,
            noteColor: m.highlight ? PkColors.teal : PkColors.inkBody,
            badge: m.badge == null
                ? null
                : PkTagBadge(
                    label: m.badge!,
                    background: const Color(0xFFE0F2FE),
                    foreground: const Color(0xFF0D5C6B),
                  ),
            selected: m.id == _selected.id,
            onTap: () => _selectMethod(m),
          ),
          if (m.id == _selected.id && subChannels != null) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3FBF9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PkColors.teal.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    m.id == 'ewallet'
                        ? 'PILIH PENYEDIA E-WALLET'
                        : 'PILIH BANK VIRTUAL ACCOUNT',
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: PkColors.tealDeep,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: subChannels.map((String ch) {
                      final bool active = ch == _channel;
                      return Semantics(
                        button: true,
                        selected: active,
                        label: 'Pilih $ch',
                        child: GestureDetector(
                          onTap: () => setState(() => _channel = ch),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active ? PkColors.teal : PkColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: active
                                    ? PkColors.teal
                                    : PkColors.hairline,
                              ),
                            ),
                            child: Text(
                              ch,
                              style: TextStyle(
                                fontFamily: PkTheme.fontFamily,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: active ? Colors.white : PkColors.ink,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),

        const PkInfoPanel(
          icon: Icons.verified_user_rounded,
          background: Color(0xFFE5EBFB),
          iconColor: Color(0xFF0A7A65),
          text:
              '100% amanah & transparan. Biaya sudah termasuk bagi hasil adil '
              'untuk terapis disabilitas netra & pendamping operasional.',
          highlights: <String>['100% amanah & transparan.'],
        ),
      ],
    );
  }
}
