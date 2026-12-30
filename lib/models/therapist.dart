/// Data contoh layar terapis/mitra (T02–T11).
class IncomingOrder {
  const IncomingOrder({
    required this.serviceName,
    required this.duration,
    required this.distance,
    required this.customerName,
    required this.addressShort,
    required this.room,
    required this.startTime,
  });

  final String serviceName;
  final int duration;
  final String distance;
  final String customerName;
  final String addressShort;
  final String room;
  final String startTime;

  String get durationLabel => '$duration Menit';
  String get packageLabel => '$serviceName $duration Menit';
  String get startTimeLabel => 'Pukul $startTime WIB';
}

class ScheduleSession {
  const ScheduleSession({
    required this.timeRange,
    required this.sessionLabel,
    required this.status,
    required this.service,
    required this.location,
    required this.iconIndex,
    this.isNext = false,
  });

  final String timeRange;
  final String sessionLabel;
  final String status;
  final String service;
  final String location;
  final int iconIndex;
  final bool isNext;
}

class EarningsSummary {
  const EarningsSummary({
    required this.total,
    required this.therapistShare,
    required this.orgShare,
    required this.therapistPercent,
    required this.orgPercent,
  });

  final int total;
  final int therapistShare;
  final int orgShare;
  final int therapistPercent;
  final int orgPercent;
}

const IncomingOrder mockIncomingOrder = IncomingOrder(
  serviceName: 'Pijat Relaksasi',
  duration: 90,
  distance: '2,4 km dari posisi Anda',
  customerName: 'Bapak Hendra Pratama',
  addressShort: 'Jl. Sudirman No. 42 (Lobi Tower A)',
  room: 'Kamar 402, Lt. 4',
  startTime: '14:00',
);

const List<ScheduleSession> mockScheduleSessions = <ScheduleSession>[
  ScheduleSession(
    timeRange: '14:00 - 15:30 WIB',
    sessionLabel: 'SESI SIANG',
    status: 'Segera Tiba',
    service: 'Pijat Relaksasi 90 Mnt',
    location: 'Kebayoran Baru',
    iconIndex: 0,
    isNext: true,
  ),
  ScheduleSession(
    timeRange: '16:30 - 17:30 WIB',
    sessionLabel: 'SESI SORE',
    status: 'Terkonfirmasi',
    service: 'Pijat Refleksi 60 Mnt',
    location: 'Gandaria Utara',
    iconIndex: 1,
  ),
  ScheduleSession(
    timeRange: '19:00 - 20:30 WIB',
    sessionLabel: 'SESI MALAM',
    status: 'Terkonfirmasi',
    service: 'Pijat Pegal Linu 90 Mnt',
    location: 'Senayan Residence',
    iconIndex: 2,
  ),
];

const EarningsSummary mockEarnings = EarningsSummary(
  total: 350000,
  therapistShare: 280000,
  orgShare: 70000,
  therapistPercent: 80,
  orgPercent: 20,
);

/// Pendamping siaga yang tampil di beranda terapis.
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
