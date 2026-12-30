/// Model kecil untuk seri terapis/mitra.
///
/// Data pesanan, jadwal, dan pendapatan kini berasal dari database
/// ([CustomerStore] + [TherapistStore]); yang tersisa di sini hanya info
/// pendamping siaga yang belum punya tabel sendiri.
class CompanionInfo {
  const CompanionInfo({
    required this.name,
    required this.fullName,
    required this.radiusLabel,
    required this.etaLabel,
    required this.phone,
  });

  final String name;
  final String fullName;
  final String radiusLabel;
  final String etaLabel;
  final String phone;
}

const CompanionInfo mockCompanion = CompanionInfo(
  name: 'Mas Hendra',
  fullName: 'Mas Hendra Pratama',
  radiusLabel: 'Radius 300m',
  etaLabel: '3 Menit Tiba',
  phone: '0812-9876-5432',
);
