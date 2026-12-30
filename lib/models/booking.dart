import 'package:flutter/material.dart';

/// Layanan pijat yang bisa dipesan pelanggan.
class MassageService {
  const MassageService({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.tag,
    this.isPopular = false,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final String? tag;
  final bool isPopular;
}

/// Pilihan durasi + harga.
class DurationOption {
  const DurationOption({
    required this.minutes,
    required this.price,
    required this.tagline,
    this.badge,
  });

  final int minutes;
  final int price;
  final String tagline;
  final String? badge;

  String get label => '$minutes Menit';
}

/// Preferensi terapis (jenis kelamin / tanpa preferensi).
class TherapistPreference {
  const TherapistPreference({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.badge,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? badge;
}

/// Metode pembayaran.
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.title,
    required this.channels,
    required this.note,
    required this.icon,
    this.badge,
    this.highlight = false,
  });

  final String id;
  final String title;
  final String channels;
  final String note;
  final IconData icon;
  final String? badge;
  final bool highlight;
}

/// Pilihan tanggal jadwal.
class ScheduleDate {
  const ScheduleDate({required this.day, required this.date});
  final String day;
  final String date;
}

/// Ringkasan profil pelanggan (data contoh).
class CustomerProfile {
  const CustomerProfile({
    required this.name,
    required this.phone,
    required this.addressShort,
    required this.addressFull,
    required this.addressLabel,
    required this.addressNote,
  });

  final String name;
  final String phone;
  final String addressShort;
  final String addressFull;
  final String addressLabel;
  final String addressNote;
}

/// Data terapis + pendamping (contoh, untuk layar lacak & ulasan).
class TherapistInfo {
  const TherapistInfo({
    required this.name,
    required this.rating,
    required this.certification,
    required this.companion,
    required this.plate,
    required this.pin,
    required this.etaMinutes,
  });

  final String name;
  final double rating;
  final String certification;
  final String companion;
  final String plate;
  final String pin;
  final int etaMinutes;
}

/// Keranjang pesanan yang diisi bertahap sepanjang alur booking.
class BookingDraft {
  BookingDraft({
    MassageService? service,
    DurationOption? duration,
    TherapistPreference? preference,
    ScheduleDate? date,
    this.time = '14:00',
    this.isNow = true,
    PaymentMethod? payment,
    String? addressLabel,
    String? addressShort,
    String? addressFull,
    String? addressNote,
    this.paymentChannel,
    this.notes = '',
    this.orderId,
    this.assignedTherapist,
  }) : service = service ?? mockServices[0],
       duration = duration ?? mockDurations[1],
       preference = preference ?? mockTherapistPreferences[2],
       date = date ?? mockDates[0],
       payment = payment ?? mockPaymentMethods[0],
       addressLabel = addressLabel ?? mockCustomer.addressLabel,
       addressShort = addressShort ?? mockCustomer.addressShort,
       addressFull = addressFull ?? mockCustomer.addressFull,
       addressNote = addressNote ?? mockCustomer.addressNote;

  MassageService service;
  DurationOption duration;
  TherapistPreference preference;
  ScheduleDate date;
  String time;
  bool isNow;
  PaymentMethod payment;
  String addressLabel;
  String addressShort;
  String addressFull;
  String addressNote;
  String? paymentChannel;
  String notes;
  String? orderId;
  TherapistInfo? assignedTherapist;

  static const int transportFee = 15000;

  int get total => duration.price;

  String get serviceSummary => '${service.name} (${duration.minutes} Menit)';

  String get scheduleSummary =>
      isNow ? 'Sekarang (segera datang)' : '${date.day}, $time WIB';

  String get preferenceLabel => preference.title;
}

String rupiah(int value) {
  final String digits = value.toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final int remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return 'Rp$out';
}

/// Format dengan spasi setelah "Rp" (gaya layar Dompet Pendapatan).
String rupiahSpace(int value) => rupiah(value).replaceFirst('Rp', 'Rp ');

// ---------------------------------------------------------------------------
// Data contoh (mock)
// ---------------------------------------------------------------------------

const List<MassageService> mockServices = <MassageService>[
  MassageService(
    id: 'relaksasi',
    name: 'Pijat Relaksasi',
    description: 'Meredakan ketegangan otot & stres',
    icon: Icons.spa_rounded,
    tag: 'POPULER',
    isPopular: true,
  ),
  MassageService(
    id: 'refleksi',
    name: 'Pijat Refleksi',
    description: 'Titik saraf kaki & tangan untuk kebugaran',
    icon: Icons.directions_walk_rounded,
  ),
  MassageService(
    id: 'pegal',
    name: 'Pijat Pegal Linu',
    description: 'Fokus area punggung, pinggang & leher',
    icon: Icons.fitness_center_rounded,
  ),
  MassageService(
    id: 'ibu_bayi',
    name: 'Pijat Ibu & Bayi',
    description: 'Sentuhan lembut pasca melahirkan',
    icon: Icons.child_friendly_rounded,
    tag: 'KHUSUS',
  ),
];

const List<DurationOption> mockDurations = <DurationOption>[
  DurationOption(
    minutes: 60,
    price: 100000,
    tagline: 'Penyegaran kilat seluruh tubuh',
  ),
  DurationOption(
    minutes: 90,
    price: 140000,
    tagline: 'Kombinasi relaksasi penuh & peregangan',
    badge: 'Paling Diminati',
  ),
  DurationOption(
    minutes: 120,
    price: 180000,
    tagline: 'Terapi menyeluruh & pemulihan mendalam',
  ),
];

const List<TherapistPreference> mockTherapistPreferences =
    <TherapistPreference>[
      TherapistPreference(
        id: 'pria',
        title: 'Terapis Laki-laki',
        subtitle: 'Terapis netra pria tersertifikasi',
        icon: Icons.man_rounded,
      ),
      TherapistPreference(
        id: 'wanita',
        title: 'Terapis Perempuan',
        subtitle: 'Terapis netra wanita tersertifikasi',
        icon: Icons.woman_rounded,
      ),
      TherapistPreference(
        id: 'apa_saja',
        title: 'Tanpa Preferensi',
        subtitle: 'Terapis terdekat yang tersedia paling cepat',
        icon: Icons.star_rounded,
        badge: 'CEPAT',
      ),
    ];

const List<ScheduleDate> mockDates = <ScheduleDate>[
  ScheduleDate(day: 'Hari Ini', date: '24 Okt'),
  ScheduleDate(day: 'Besok', date: '25 Okt'),
  ScheduleDate(day: 'Sabtu', date: '26 Okt'),
];

const List<String> mockTimes = <String>['14:00', '16:30', '19:00'];

const List<PaymentMethod> mockPaymentMethods = <PaymentMethod>[
  PaymentMethod(
    id: 'ewallet',
    title: 'E-Wallet',
    channels: 'GoPay, OVO, ShopeePay, DANA',
    note: 'Instan & tanpa biaya admin',
    icon: Icons.account_balance_wallet_rounded,
    badge: 'Gratis Biaya',
    highlight: true,
  ),
  PaymentMethod(
    id: 'va',
    title: 'Transfer Virtual Account',
    channels: 'BCA, Mandiri, BRI, BNI',
    note: 'Konfirmasi otomatis 24 jam',
    icon: Icons.account_balance_rounded,
  ),
  PaymentMethod(
    id: 'tunai',
    title: 'Tunai (Bayar Langsung)',
    channels: 'Serahkan ke pendamping terapis',
    note: 'Siapkan uang pas selesai sesi',
    icon: Icons.payments_rounded,
  ),
];

const CustomerProfile mockCustomer = CustomerProfile(
  name: 'Budi Santoso',
  phone: '812-3456-7890',
  addressShort: 'Jl. Sudirman No. 42, Jakarta Selatan',
  addressFull:
      'Jl. Sudirman No. 42, RT 04 / RW 02, Kebayoran Baru, '
      'Jakarta Selatan',
  addressLabel: 'Rumah Pribadi',
  addressNote: 'Rumah pagar putih sebelah warung Bu Ida',
);

const TherapistInfo mockTherapist = TherapistInfo(
  name: 'Pak Slamet',
  rating: 4.9,
  certification: 'Sertifikasi BNSP • Pijat Tuna Netra',
  companion: 'Mas Hendra',
  plate: 'B 4821 PK',
  pin: '4892',
  etaMinutes: 12,
);

/// Warna badge kecil (POPULER / KHUSUS / CEPAT / label lain).
class PkTagStyle {
  const PkTagStyle(this.bg, this.fg);
  final Color bg;
  final Color fg;

  static const PkTagStyle peach = PkTagStyle(
    Color(0xFFFBE6CE),
    Color(0xFF8A4B18),
  );
  static const PkTagStyle lavender = PkTagStyle(
    Color(0xFFEAECF5),
    Color(0xFF3E445B),
  );
}
