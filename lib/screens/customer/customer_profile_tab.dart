import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/auth/auth_store.dart';
import '../../data/customer_store.dart';
import '../../models/app_role.dart';
import '../../models/booking.dart';
import '../../models/customer_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pk_flow.dart';
import '../../widgets/pk_widgets.dart';
import 'customer_sheets.dart';

/// Tab 3 Pelanggan — Profil lengkap (edit profil, alamat tersimpan, pembayaran
/// favorit, dan pengaturan aksesibilitas — semuanya tersimpan ke database).
class CustomerProfileTab extends StatelessWidget {
  const CustomerProfileTab({
    super.key,
    required this.role,
    required this.onToast,
  });

  final AppRole role;
  final void Function(String message) onToast;

  Future<void> _logout(BuildContext context) async {
    await AuthStore.instance.logout();
    if (!context.mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final CustomerStore store = CustomerStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final CustomerAccount account = store.account;
        final List<SavedAddress> addresses = store.addresses;
        final CustomerSettings settings = store.settings;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Profil',
                      style: TextStyle(
                        fontFamily: PkTheme.fontFamily,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: PkColors.ink,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final bool? updated = await showEditProfileSheet(context);
                      if (updated == true) {
                        onToast('Profil pelanggan diperbarui.');
                      }
                    },
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 17,
                      color: PkColors.teal,
                    ),
                    label: const Text(
                      'Edit',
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

              // ---- Kartu identitas ----
              PkCard(
                radius: 18,
                padding: const EdgeInsets.all(16),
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
                                account.name,
                                style: const TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: PkColors.ink,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '+62 ${account.phone}',
                                style: const TextStyle(
                                  fontFamily: PkTheme.fontFamily,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: PkColors.inkSoft,
                                ),
                              ),
                              if (account.email.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  account.email,
                                  style: const TextStyle(
                                    fontFamily: PkTheme.fontFamily,
                                    fontSize: 12,
                                    color: PkColors.muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        PkChip(
                          label:
                              'MASUK SEBAGAI ${role.shortLabel.toUpperCase()}',
                          background: role.tagBg,
                          foreground: role.tagInk,
                        ),
                        if (account.verified)
                          const PkChip(
                            label: 'TERVERIFIKASI',
                            icon: Icons.verified_rounded,
                            background: PkColors.mintSoft2,
                            foreground: PkColors.tealDeep,
                            iconColor: PkColors.teal,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _ProfileStat(
                            value: '${store.activeOrders.length}',
                            label: 'Aktif',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProfileStat(
                            value: '${store.completedOrders.length}',
                            label: 'Selesai',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ProfileStat(
                            value: '${addresses.length}',
                            label: 'Alamat',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ---- Alamat tersimpan ----
              Row(
                children: <Widget>[
                  const Expanded(child: PkSectionLabel('ALAMAT TERSIMPAN')),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      final SavedAddress? added = await showAddressFormSheet(
                        context,
                      );
                      if (added != null) {
                        onToast('Alamat "${added.label}" disimpan.');
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Text(
                        '+ Tambah Alamat',
                        style: TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PkColors.teal,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              PkCard(
                radius: 16,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < addresses.length; i++) ...<Widget>[
                      _AddressRow(
                        address: addresses[i],
                        canDelete: addresses.length > 1,
                        onSelect: () async {
                          await store.selectPrimaryAddress(addresses[i].id);
                          onToast(
                            '"${addresses[i].label}" dijadikan alamat utama.',
                          );
                        },
                        onEdit: () async {
                          final SavedAddress? edited =
                              await showAddressFormSheet(
                                context,
                                existing: addresses[i],
                              );
                          if (edited != null) {
                            onToast('Alamat "${edited.label}" diperbarui.');
                          }
                        },
                        onDelete: () async {
                          final bool ok = await store.deleteAddress(
                            addresses[i].id,
                          );
                          if (ok) {
                            onToast('Alamat "${addresses[i].label}" dihapus.');
                          }
                        },
                      ),
                      if (i != addresses.length - 1)
                        const Divider(
                          height: 1,
                          indent: 14,
                          endIndent: 14,
                          color: PkColors.hairline,
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ---- Metode pembayaran favorit ----
              const PkSectionLabel('METODE PEMBAYARAN FAVORIT'),
              const SizedBox(height: 8),
              PkCard(
                radius: 16,
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: <Widget>[
                    for (final PaymentMethod m
                        in mockPaymentMethods) ...<Widget>[
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          await store.updateSettings(
                            settings.copyWith(defaultPaymentId: m.id),
                          );
                          onToast('Pembayaran favorit: ${m.title}.');
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: settings.defaultPaymentId == m.id
                                      ? PkColors.mintSoft
                                      : const Color(0xFFEEF0FA),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  m.icon,
                                  size: 19,
                                  color: settings.defaultPaymentId == m.id
                                      ? PkColors.teal
                                      : PkColors.inkSoft,
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      m.title,
                                      style: const TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: PkColors.ink,
                                      ),
                                    ),
                                    Text(
                                      m.channels,
                                      style: const TextStyle(
                                        fontFamily: PkTheme.fontFamily,
                                        fontSize: 11.5,
                                        color: PkColors.inkSoft,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PkRadioDot(
                                selected: settings.defaultPaymentId == m.id,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ---- Pengaturan aksesibilitas ----
              const PkSectionLabel('AKSESIBILITAS & NOTIFIKASI'),
              const SizedBox(height: 8),
              PkCard(
                radius: 16,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Column(
                  children: <Widget>[
                    _SettingToggleRow(
                      icon: Icons.record_voice_over_rounded,
                      title: 'Panduan Suara & Narasi',
                      subtitle: 'Aktifkan bantuan narasi saat memilih layanan',
                      value: settings.voiceNarration,
                      onChanged: (bool v) async {
                        await store.updateSettings(
                          settings.copyWith(voiceNarration: v),
                        );
                        onToast(
                          v
                              ? 'Panduan suara diaktifkan.'
                              : 'Panduan suara dinonaktifkan.',
                        );
                      },
                    ),
                    const Divider(height: 1, color: PkColors.hairline),
                    _SettingToggleRow(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Pengingat WhatsApp & SMS',
                      subtitle: 'Kirim pengingat jadwal & PIN tiba otomatis',
                      value: settings.whatsappReminder,
                      onChanged: (bool v) async {
                        await store.updateSettings(
                          settings.copyWith(whatsappReminder: v),
                        );
                      },
                    ),
                    const Divider(height: 1, color: PkColors.hairline),
                    _SettingToggleRow(
                      icon: Icons.contrast_rounded,
                      title: 'Peta Kontras Tinggi',
                      subtitle: 'Tingkatkan keterbacaan peta lokasi',
                      value: settings.highContrastMap,
                      onChanged: (bool v) async {
                        await store.updateSettings(
                          settings.copyWith(highContrastMap: v),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const PkInfoPanel(
                icon: Icons.verified_user_outlined,
                text:
                    'Data profil, alamat, pesanan, dan ulasan Anda tersimpan '
                    'aman di database lokal perangkat.',
                highlights: <String>['database lokal'],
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
      },
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5FB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: PkColors.teal,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: PkColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.address,
    required this.canDelete,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedAddress address;
  final bool canDelete;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              address.isPrimary
                  ? Icons.location_on_rounded
                  : Icons.location_on_outlined,
              size: 20,
              color: address.isPrimary ? PkColors.teal : PkColors.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        address.label,
                        style: const TextStyle(
                          fontFamily: PkTheme.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: PkColors.ink,
                        ),
                      ),
                      if (address.isPrimary)
                        const PkTagBadge(
                          label: 'UTAMA',
                          background: PkColors.mintSoft2,
                          foreground: PkColors.tealDeep,
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address.addressShort,
                    style: const TextStyle(
                      fontFamily: PkTheme.fontFamily,
                      fontSize: 12.5,
                      color: PkColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              color: PkColors.inkSoft,
              tooltip: 'Ubah alamat',
              onPressed: onEdit,
            ),
            if (canDelete)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                color: PkColors.danger,
                tooltip: 'Hapus alamat',
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingToggleRow extends StatelessWidget {
  const _SettingToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: PkColors.teal),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: PkColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: PkTheme.fontFamily,
                    fontSize: 11.5,
                    color: PkColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: PkColors.teal,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
