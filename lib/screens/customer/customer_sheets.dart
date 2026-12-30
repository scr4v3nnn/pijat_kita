import 'package:flutter/material.dart';

import '../../data/customer_store.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';

/// Bottom sheet untuk memilih, menambah, atau mengubah alamat tersimpan.
Future<SavedAddress?> showAddressPickerSheet(
  BuildContext context, {
  String? selectedLabel,
  bool persistAsPrimary = true,
}) {
  return showModalBottomSheet<SavedAddress>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PkColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext ctx) => _AddressPickerSheet(
      selectedLabel: selectedLabel,
      persistAsPrimary: persistAsPrimary,
    ),
  );
}

class _AddressPickerSheet extends StatelessWidget {
  const _AddressPickerSheet({
    this.selectedLabel,
    required this.persistAsPrimary,
  });

  final String? selectedLabel;
  final bool persistAsPrimary;

  @override
  Widget build(BuildContext context) {
    final CustomerStore store = CustomerStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final List<SavedAddress> addresses = store.addresses;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Pilih Alamat Layanan',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: PkColors.inkTitle,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final SavedAddress? added = await showAddressFormSheet(
                          context,
                        );
                        if (added != null && context.mounted) {
                          Navigator.of(context).pop(added);
                        }
                      },
                      icon: const Icon(
                        Icons.add_location_alt_outlined,
                        size: 18,
                        color: PkColors.teal,
                      ),
                      label: const Text(
                        'Tambah',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontWeight: FontWeight.w700,
                          color: PkColors.teal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Alamat utama dipakai otomatis saat Anda memesan.',
                  style: TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 12.5,
                    color: PkColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.48,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: addresses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int i) {
                      final SavedAddress addr = addresses[i];
                      final bool active = selectedLabel != null
                          ? addr.label == selectedLabel
                          : addr.isPrimary;
                      return PkCard(
                        radius: 16,
                        padding: const EdgeInsets.all(14),
                        color: active
                            ? const Color(0xFFF3FBF9)
                            : PkColors.surface,
                        border: Border.all(
                          color: active ? PkColors.teal : PkColors.hairline,
                          width: active ? 1.5 : 1,
                        ),
                        onTap: () async {
                          if (persistAsPrimary) {
                            await store.selectPrimaryAddress(addr.id);
                          }
                          if (context.mounted) {
                            Navigator.of(context).pop(addr);
                          }
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: active
                                    ? PkColors.teal
                                    : const Color(0xFFEEF0FA),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                Icons.location_on_rounded,
                                size: 20,
                                color: active ? Colors.white : PkColors.teal,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        addr.label,
                                        style: const TextStyle(
                                          fontFamily: PkTheme.fontFamily,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: PkColors.ink,
                                        ),
                                      ),
                                      if (addr.isPrimary)
                                        const PkTagBadge(
                                          label: 'UTAMA',
                                          background: PkColors.mintSoft2,
                                          foreground: PkColors.tealDeep,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    addr.addressFull,
                                    style: const TextStyle(
                                      fontFamily: PkTheme.fontFamily,
                                      fontSize: 12.5,
                                      height: 1.38,
                                      color: PkColors.inkBody,
                                    ),
                                  ),
                                  if (addr.note.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 5),
                                    Text(
                                      'Patokan: ${addr.note}',
                                      style: const TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: PkColors.inkSoft,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              children: <Widget>[
                                PkRadioDot(selected: active),
                                const SizedBox(height: 8),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => showAddressFormSheet(
                                    context,
                                    existing: addr,
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.edit_outlined,
                                      size: 17,
                                      color: PkColors.inkSoft,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Bottom sheet form tambah / ubah alamat tersimpan.
Future<SavedAddress?> showAddressFormSheet(
  BuildContext context, {
  SavedAddress? existing,
}) {
  return showModalBottomSheet<SavedAddress>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PkColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext ctx) => _AddressFormSheet(existing: existing),
  );
}

class _AddressFormSheet extends StatefulWidget {
  const _AddressFormSheet({this.existing});

  final SavedAddress? existing;

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  late final TextEditingController _label = TextEditingController(
    text: widget.existing?.label ?? '',
  );
  late final TextEditingController _short = TextEditingController(
    text: widget.existing?.addressShort ?? '',
  );
  late final TextEditingController _full = TextEditingController(
    text: widget.existing?.addressFull ?? '',
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.existing?.note ?? '',
  );
  late bool _setPrimary = widget.existing?.isPrimary ?? true;
  String? _labelErr;
  String? _fullErr;

  @override
  void dispose() {
    _label.dispose();
    _short.dispose();
    _full.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String label = _label.text.trim();
    final String full = _full.text.trim();
    final String shortText = _short.text.trim().isEmpty
        ? full
        : _short.text.trim();

    setState(() {
      _labelErr = label.isEmpty ? 'Label alamat wajib diisi.' : null;
      _fullErr = full.isEmpty ? 'Alamat lengkap wajib diisi.' : null;
    });
    if (_labelErr != null || _fullErr != null) return;

    final SavedAddress saved = await CustomerStore.instance.saveAddress(
      id: widget.existing?.id,
      label: label,
      addressShort: shortText,
      addressFull: full,
      note: _note.text.trim(),
      setAsPrimary: _setPrimary,
    );
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bool isEdit = widget.existing != null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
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
              isEdit ? 'Ubah Alamat Layanan' : 'Tambah Alamat Baru',
              style: const TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: PkColors.inkTitle,
              ),
            ),
            const SizedBox(height: 14),
            const Text('Label Alamat', style: PkTheme.fieldLabel),
            const SizedBox(height: 6),
            PkField(
              controller: _label,
              icon: Icons.label_outline_rounded,
              hintText: 'Contoh: Rumah Pribadi, Apartemen, Kantor',
              textCapitalization: TextCapitalization.words,
              errorText: _labelErr,
            ),
            const SizedBox(height: 12),
            const Text('Ringkasan Jalan / Area', style: PkTheme.fieldLabel),
            const SizedBox(height: 6),
            PkField(
              controller: _short,
              icon: Icons.map_outlined,
              hintText: 'Contoh: Jl. Kemang Raya No. 12, Jakarta Selatan',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            const Text('Alamat Lengkap', style: PkTheme.fieldLabel),
            const SizedBox(height: 6),
            PkField(
              controller: _full,
              icon: Icons.location_on_outlined,
              hintText: 'Jalan, RT/RW, Kelurahan, Kecamatan, Kota',
              textCapitalization: TextCapitalization.sentences,
              errorText: _fullErr,
            ),
            const SizedBox(height: 12),
            const Text('Patokan untuk Pendamping', style: PkTheme.fieldLabel),
            const SizedBox(height: 6),
            PkField(
              controller: _note,
              icon: Icons.edit_note_rounded,
              hintText: 'Contoh: Rumah pagar putih sebelah minimarket',
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Checkbox(
                  value: _setPrimary,
                  onChanged: (bool? v) =>
                      setState(() => _setPrimary = v ?? true),
                ),
                const Expanded(
                  child: Text(
                    'Jadikan alamat layanan utama',
                    style: TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: PkColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PkPrimaryButton(
              label: isEdit ? 'Simpan Perubahan' : 'Simpan Alamat',
              icon: Icons.check_rounded,
              background: PkColors.teal,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet daftar notifikasi pelanggan dari database lokal.
Future<void> showNotificationsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PkColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext ctx) {
      final CustomerStore store = CustomerStore.instance;
      return ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? _) {
          final List<CustomerNotification> items = store.notifications;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Notifikasi',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: PkColors.inkTitle,
                          ),
                        ),
                      ),
                      if (store.unreadNotificationCount > 0)
                        TextButton(
                          onPressed: () => store.markAllNotificationsRead(),
                          child: const Text(
                            'Tandai dibaca',
                            style: TextStyle(
                              fontFamily: PkTheme.fontFamily,
                              fontWeight: FontWeight.w700,
                              color: PkColors.teal,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (items.isEmpty)
                    const PkInfoPanel(
                      icon: Icons.notifications_none_rounded,
                      text: 'Belum ada notifikasi aktivitas pesanan.',
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.52,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (BuildContext context, int i) {
                          final CustomerNotification n = items[i];
                          return PkCard(
                            radius: 15,
                            padding: const EdgeInsets.all(14),
                            color: n.isRead
                                ? PkColors.surface
                                : const Color(0xFFF1FBF9),
                            border: Border.all(
                              color: n.isRead
                                  ? PkColors.hairline
                                  : PkColors.teal.withValues(alpha: 0.35),
                            ),
                            onTap: () => store.markNotificationRead(n.id),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: n.isRead
                                        ? const Color(0xFFEEF0FA)
                                        : PkColors.mintSoft2,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    n.category == 'order'
                                        ? Icons.spa_rounded
                                        : Icons.notifications_active_outlined,
                                    size: 18,
                                    color: PkColors.teal,
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: Text(
                                              n.title,
                                              style: const TextStyle(
                                                fontFamily: PkTheme.fontFamily,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                                color: PkColors.ink,
                                              ),
                                            ),
                                          ),
                                          if (!n.isRead)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: PkColors.teal,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        n.body,
                                        style: const TextStyle(
                                          fontFamily: PkTheme.fontFamily,
                                          fontSize: 12.5,
                                          height: 1.4,
                                          color: PkColors.inkSoft,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        formatOrderDateTime(n.createdAt),
                                        style: const TextStyle(
                                          fontFamily: PkTheme.fontFamily,
                                          fontSize: 11,
                                          color: PkColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Bottom sheet ringkasan cepat profil pelanggan (untuk tombol avatar appbar).
Future<void> showQuickCustomerProfileSheet(BuildContext context) {
  final CustomerStore store = CustomerStore.instance;
  final CustomerAccount acc = store.account;
  final SavedAddress addr = store.primaryAddress;
  return showModalBottomSheet<void>(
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
            Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: PkColors.mintSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 28,
                    color: PkColors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        acc.name,
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: PkColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '+62 ${acc.phone}',
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 13,
                          color: PkColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const PkTagBadge(
                  label: 'TERVERIFIKASI',
                  icon: Icons.verified_rounded,
                  background: PkColors.mintSoft2,
                  foreground: PkColors.tealDeep,
                ),
              ],
            ),
            const SizedBox(height: 14),
            PkInfoPanel(
              icon: Icons.location_on_outlined,
              text: 'Alamat utama: ${addr.label}, ${addr.addressShort}',
              highlights: <String>[addr.label],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Bottom sheet detail lengkap & struk pesanan pelanggan.
Future<void> showOrderDetailSheet(BuildContext context, CustomerOrder order) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PkColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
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
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        order.orderCode,
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PkColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.serviceSummary,
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: PkColors.inkTitle,
                        ),
                      ),
                    ],
                  ),
                ),
                PkTagBadge(
                  label: order.status.badgeLabel,
                  background: order.status.bgColor,
                  foreground: order.status.fgColor,
                ),
              ],
            ),
            const SizedBox(height: 14),
            PkCard(
              radius: 16,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  _ReceiptRow(
                    label: 'Waktu Pemesanan',
                    value: formatOrderDateTime(order.createdAt),
                  ),
                  _ReceiptRow(
                    label: 'Jadwal Sesi',
                    value: order.scheduleSummary,
                  ),
                  _ReceiptRow(label: 'Terapis', value: order.therapistName),
                  _ReceiptRow(
                    label: 'Pendamping Dinsos',
                    value: '${order.companionName} (${order.plate})',
                  ),
                  _ReceiptRow(
                    label: 'Lokasi',
                    value: '${order.addressLabel} • ${order.addressShort}',
                  ),
                  _ReceiptRow(label: 'Pembayaran', value: order.paymentDisplay),
                  if (order.notes.isNotEmpty)
                    _ReceiptRow(label: 'Catatan Khusus', value: order.notes),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: PkColors.hairline),
                  ),
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: PkColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        rupiah(order.price),
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: PkColors.teal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (order.review != null) ...<Widget>[
              const SizedBox(height: 12),
              PkCard(
                radius: 16,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Text(
                          'Ulasan Anda',
                          style: TextStyle(
                            fontFamily: PkTheme.fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: PkColors.ink,
                          ),
                        ),
                        const Spacer(),
                        for (int i = 1; i <= 5; i++)
                          Icon(
                            i <= order.review!.rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 16,
                            color: const Color(0xFFF5A623),
                          ),
                      ],
                    ),
                    if (order.review!.likedTags.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: order.review!.likedTags
                            .map(
                              (String t) => PkTagBadge(
                                label: t,
                                background: PkColors.mintSoft2,
                                foreground: PkColors.tealDeep,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    if (order.review!.comment.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        '“${order.review!.comment}”',
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 12.5,
                          height: 1.4,
                          fontStyle: FontStyle.italic,
                          color: PkColors.inkBody,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 12.5,
                color: PkColors.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: PkColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet edit profil pelanggan (tersimpan ke database).
Future<bool?> showEditProfileSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PkColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (BuildContext ctx) => const _EditProfileSheet(),
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _name = TextEditingController(
    text: CustomerStore.instance.account.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: CustomerStore.instance.account.phone,
  );
  late final TextEditingController _email = TextEditingController(
    text: CustomerStore.instance.account.email,
  );
  String? _nameErr;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 3) {
      setState(() => _nameErr = 'Nama lengkap minimal 3 karakter.');
      return;
    }
    await CustomerStore.instance.updateAccount(
      name: _name.text,
      phone: _phone.text,
      email: _email.text,
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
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
            const Text(
              'Ubah Profil Pelanggan',
              style: TextStyle(
                fontFamily: PkTheme.fontFamily,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: PkColors.inkTitle,
              ),
            ),
            const SizedBox(height: 14),
            const Text('Nama Lengkap', style: PkTheme.fieldLabel),
            const SizedBox(height: 6),
            PkField(
              controller: _name,
              icon: Icons.person_outline_rounded,
              hintText: 'Nama sesuai identitas',
              textCapitalization: TextCapitalization.words,
              errorText: _nameErr,
            ),
            const SizedBox(height: 12),
            const Text('Nomor Handphone', style: PkTheme.fieldLabel),
            const SizedBox(height: 6),
            PkField(
              controller: _phone,
              icon: Icons.smartphone_rounded,
              iconColor: PkColors.teal,
              prefixText: '+62',
              hintText: '812-3456-7890',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            const Text('Email (Opsional)', style: PkTheme.fieldLabel),
            const SizedBox(height: 6),
            PkField(
              controller: _email,
              icon: Icons.mail_outline_rounded,
              hintText: 'nama@email.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 16),
            PkPrimaryButton(
              label: 'Simpan Profil',
              icon: Icons.check_rounded,
              background: PkColors.teal,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
