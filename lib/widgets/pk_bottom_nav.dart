import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class PkNavItem {
  const PkNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const List<PkNavItem> kCustomerNavItems = <PkNavItem>[
  PkNavItem(
    label: 'Beranda',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  PkNavItem(
    label: 'Pesanan',
    icon: Icons.receipt_long_outlined,
    activeIcon: Icons.receipt_long_rounded,
  ),
  PkNavItem(
    label: 'Riwayat',
    icon: Icons.history_rounded,
    activeIcon: Icons.history_rounded,
  ),
  PkNavItem(
    label: 'Profil',
    icon: Icons.account_circle_outlined,
    activeIcon: Icons.account_circle_rounded,
  ),
];

/// Bilah navigasi bawah 4 tab.
class PkBottomNav extends StatelessWidget {
  const PkBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  final List<PkNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PkColors.surface,
        border: Border(top: BorderSide(color: PkColors.hairline)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x0F1B2238),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    active: i == index,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final PkNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = active ? PkColors.teal : const Color(0xFF6B7280);
    return Semantics(
      button: true,
      selected: active,
      label: 'Tab ${item.label}',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                active ? item.activeIcon : item.icon,
                size: 23,
                color: color,
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                style: TextStyle(
                  fontFamily: PkTheme.fontFamily,
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
