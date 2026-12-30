import 'dart:convert';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'booking.dart';

/// Akun profil pelanggan yang tersimpan di database lokal.
class CustomerAccount {
  const CustomerAccount({
    required this.id,
    required this.name,
    required this.phone,
    this.email = 'budi.santoso@pijatkita.id',
    this.verified = true,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool verified;

  CustomerAccount copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    bool? verified,
  }) {
    return CustomerAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      verified: verified ?? this.verified,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'verified': verified ? 1 : 0,
  };

  factory CustomerAccount.fromMap(Map<String, Object?> map) {
    return CustomerAccount(
      id: map['id'] as String? ?? 'cust_default',
      name: map['name'] as String? ?? mockCustomer.name,
      phone: map['phone'] as String? ?? mockCustomer.phone,
      email: map['email'] as String? ?? 'budi.santoso@pijatkita.id',
      verified: (map['verified'] as int? ?? 1) == 1,
    );
  }
}

/// Alamat layanan tersimpan milik pelanggan.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.addressShort,
    required this.addressFull,
    required this.note,
    this.isPrimary = false,
  });

  final String id;
  final String label;
  final String addressShort;
  final String addressFull;
  final String note;
  final bool isPrimary;

  SavedAddress copyWith({
    String? id,
    String? label,
    String? addressShort,
    String? addressFull,
    String? note,
    bool? isPrimary,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      addressShort: addressShort ?? this.addressShort,
      addressFull: addressFull ?? this.addressFull,
      note: note ?? this.note,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'label': label,
    'address_short': addressShort,
    'address_full': addressFull,
    'note': note,
    'is_primary': isPrimary ? 1 : 0,
  };

  factory SavedAddress.fromMap(Map<String, Object?> map) {
    return SavedAddress(
      id: map['id'] as String,
      label: map['label'] as String,
      addressShort: map['address_short'] as String,
      addressFull: map['address_full'] as String,
      note: map['note'] as String? ?? '',
      isPrimary: (map['is_primary'] as int? ?? 0) == 1,
    );
  }
}

/// Status pesanan pelanggan.
enum OrderStatus {
  waitingTherapist(
    code: 'waiting_therapist',
    badgeLabel: 'MENCARI TERAPIS',
    headline: 'Menunggu Konfirmasi Terapis',
    bannerLabel: 'MENGHUBUNGKAN MITRA TERDEKAT',
    bgColor: Color(0xFFFFF0D8),
    fgColor: Color(0xFF8A4B18),
    stepIndex: 0,
  ),
  onTheWay(
    code: 'on_the_way',
    badgeLabel: 'DALAM PERJALANAN',
    headline: 'Terapis Dalam Perjalanan',
    bannerLabel: 'SEDANG BERJALAN MENUJU LOKASI',
    bgColor: Color(0xFFDDF7F1),
    fgColor: PkColors.tealDeep,
    stepIndex: 1,
  ),
  arrived(
    code: 'arrived',
    badgeLabel: 'SUDAH TIBA',
    headline: 'Terapis Tiba di Lokasi',
    bannerLabel: 'SEBUTKAN PIN TIBA KE PENDAMPING',
    bgColor: Color(0xFFE0F2FE),
    fgColor: Color(0xFF0D5C6B),
    stepIndex: 2,
  ),
  inProgress(
    code: 'in_progress',
    badgeLabel: 'SESI BERLANGSUNG',
    headline: 'Sesi Pijat Sedang Berlangsung',
    bannerLabel: 'TERAPI SEDANG BERJALAN',
    bgColor: PkColors.indigoSoft2,
    fgColor: PkColors.indigoInk,
    stepIndex: 3,
  ),
  completed(
    code: 'completed',
    badgeLabel: 'SELESAI',
    headline: 'Sesi Pijat Selesai',
    bannerLabel: 'LAYANAN TELAH SELESAI',
    bgColor: PkColors.greenOkSoft,
    fgColor: PkColors.greenOk,
    stepIndex: 4,
  ),
  cancelled(
    code: 'cancelled',
    badgeLabel: 'DIBATALKAN',
    headline: 'Pesanan Dibatalkan',
    bannerLabel: 'PESANAN DIBATALKAN PELANGGAN',
    bgColor: PkColors.dangerSoft,
    fgColor: PkColors.danger,
    stepIndex: -1,
  );

  const OrderStatus({
    required this.code,
    required this.badgeLabel,
    required this.headline,
    required this.bannerLabel,
    required this.bgColor,
    required this.fgColor,
    required this.stepIndex,
  });

  final String code;
  final String badgeLabel;
  final String headline;
  final String bannerLabel;
  final Color bgColor;
  final Color fgColor;
  final int stepIndex;

  bool get isActive =>
      this == OrderStatus.waitingTherapist ||
      this == OrderStatus.onTheWay ||
      this == OrderStatus.arrived ||
      this == OrderStatus.inProgress;

  bool get isHistory => !isActive;

  static OrderStatus fromCode(String code) {
    for (final OrderStatus status in OrderStatus.values) {
      if (status.code == code) return status;
    }
    return OrderStatus.onTheWay;
  }
}

/// Ulasan pelanggan terhadap sesi pijat yang selesai.
class OrderReview {
  const OrderReview({
    required this.id,
    required this.orderId,
    required this.therapistName,
    required this.rating,
    required this.likedTags,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final String therapistName;
  final int rating;
  final List<String> likedTags;
  final String comment;
  final DateTime createdAt;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'order_id': orderId,
    'therapist_name': therapistName,
    'rating': rating,
    'liked_tags_json': jsonEncode(likedTags),
    'comment': comment,
    'created_at': createdAt.toIso8601String(),
  };

  factory OrderReview.fromMap(Map<String, Object?> map) {
    final String rawTags = map['liked_tags_json'] as String? ?? '[]';
    final List<dynamic> decoded = jsonDecode(rawTags) as List<dynamic>;
    return OrderReview(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      therapistName: map['therapist_name'] as String,
      rating: map['rating'] as int? ?? 5,
      likedTags: decoded.map((dynamic e) => e.toString()).toList(),
      comment: map['comment'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Pesanan pelanggan yang tersimpan permanen di database lokal.
class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.orderCode,
    required this.serviceId,
    required this.serviceName,
    required this.durationMinutes,
    required this.price,
    required this.transportFee,
    required this.preferenceId,
    required this.preferenceTitle,
    required this.isNow,
    required this.scheduleDay,
    required this.scheduleDate,
    required this.scheduleTime,
    required this.addressLabel,
    required this.addressShort,
    required this.addressFull,
    required this.addressNote,
    required this.paymentId,
    required this.paymentTitle,
    this.paymentChannel,
    required this.therapistName,
    required this.therapistRating,
    required this.therapistCertification,
    required this.companionName,
    required this.plate,
    required this.pin,
    required this.etaMinutes,
    this.notes = '',
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.review,
  });

  final String id;
  final String orderCode;
  final String serviceId;
  final String serviceName;
  final int durationMinutes;
  final int price;
  final int transportFee;
  final String preferenceId;
  final String preferenceTitle;
  final bool isNow;
  final String scheduleDay;
  final String scheduleDate;
  final String scheduleTime;
  final String addressLabel;
  final String addressShort;
  final String addressFull;
  final String addressNote;
  final String paymentId;
  final String paymentTitle;
  final String? paymentChannel;
  final String therapistName;
  final double therapistRating;
  final String therapistCertification;
  final String companionName;
  final String plate;
  final String pin;
  final int etaMinutes;
  final String notes;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final OrderReview? review;

  String get serviceSummary => '$serviceName ($durationMinutes Menit)';

  String get scheduleSummary =>
      isNow ? 'Sekarang (segera datang)' : '$scheduleDay, $scheduleTime WIB';

  String get paymentDisplay => paymentChannel == null || paymentChannel!.isEmpty
      ? paymentTitle
      : '$paymentTitle • $paymentChannel';

  TherapistInfo get therapistInfo => TherapistInfo(
    name: therapistName,
    rating: therapistRating,
    certification: therapistCertification,
    companion: companionName,
    plate: plate,
    pin: pin,
    etaMinutes: etaMinutes,
  );

  CustomerOrder copyWith({
    OrderStatus? status,
    DateTime? updatedAt,
    OrderReview? review,
    int? etaMinutes,
    String? therapistName,
  }) {
    return CustomerOrder(
      id: id,
      orderCode: orderCode,
      serviceId: serviceId,
      serviceName: serviceName,
      durationMinutes: durationMinutes,
      price: price,
      transportFee: transportFee,
      preferenceId: preferenceId,
      preferenceTitle: preferenceTitle,
      isNow: isNow,
      scheduleDay: scheduleDay,
      scheduleDate: scheduleDate,
      scheduleTime: scheduleTime,
      addressLabel: addressLabel,
      addressShort: addressShort,
      addressFull: addressFull,
      addressNote: addressNote,
      paymentId: paymentId,
      paymentTitle: paymentTitle,
      paymentChannel: paymentChannel,
      therapistName: therapistName ?? this.therapistName,
      therapistRating: therapistRating,
      therapistCertification: therapistCertification,
      companionName: companionName,
      plate: plate,
      pin: pin,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      notes: notes,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      review: review ?? this.review,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'order_code': orderCode,
    'service_id': serviceId,
    'service_name': serviceName,
    'duration_minutes': durationMinutes,
    'price': price,
    'transport_fee': transportFee,
    'preference_id': preferenceId,
    'preference_title': preferenceTitle,
    'is_now': isNow ? 1 : 0,
    'schedule_day': scheduleDay,
    'schedule_date': scheduleDate,
    'schedule_time': scheduleTime,
    'address_label': addressLabel,
    'address_short': addressShort,
    'address_full': addressFull,
    'address_note': addressNote,
    'payment_id': paymentId,
    'payment_title': paymentTitle,
    'payment_channel': paymentChannel,
    'therapist_name': therapistName,
    'therapist_rating': therapistRating,
    'therapist_certification': therapistCertification,
    'companion_name': companionName,
    'plate': plate,
    'pin': pin,
    'eta_minutes': etaMinutes,
    'notes': notes,
    'status': status.code,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory CustomerOrder.fromMap(
    Map<String, Object?> map, {
    OrderReview? review,
  }) {
    return CustomerOrder(
      id: map['id'] as String,
      orderCode: map['order_code'] as String,
      serviceId: map['service_id'] as String,
      serviceName: map['service_name'] as String,
      durationMinutes: map['duration_minutes'] as int,
      price: map['price'] as int,
      transportFee: map['transport_fee'] as int? ?? 0,
      preferenceId: map['preference_id'] as String,
      preferenceTitle: map['preference_title'] as String,
      isNow: (map['is_now'] as int? ?? 1) == 1,
      scheduleDay: map['schedule_day'] as String? ?? 'Hari Ini',
      scheduleDate: map['schedule_date'] as String? ?? '24 Okt',
      scheduleTime: map['schedule_time'] as String? ?? '14:00',
      addressLabel:
          map['address_label'] as String? ?? mockCustomer.addressLabel,
      addressShort:
          map['address_short'] as String? ?? mockCustomer.addressShort,
      addressFull: map['address_full'] as String? ?? mockCustomer.addressFull,
      addressNote: map['address_note'] as String? ?? mockCustomer.addressNote,
      paymentId: map['payment_id'] as String? ?? 'ewallet',
      paymentTitle: map['payment_title'] as String? ?? 'E-Wallet',
      paymentChannel: map['payment_channel'] as String?,
      therapistName: map['therapist_name'] as String? ?? mockTherapist.name,
      therapistRating: (map['therapist_rating'] as num? ?? mockTherapist.rating)
          .toDouble(),
      therapistCertification:
          map['therapist_certification'] as String? ??
          mockTherapist.certification,
      companionName:
          map['companion_name'] as String? ?? mockTherapist.companion,
      plate: map['plate'] as String? ?? mockTherapist.plate,
      pin: map['pin'] as String? ?? mockTherapist.pin,
      etaMinutes: map['eta_minutes'] as int? ?? mockTherapist.etaMinutes,
      notes: map['notes'] as String? ?? '',
      status: OrderStatus.fromCode(map['status'] as String? ?? 'on_the_way'),
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
      review: review,
    );
  }
}

/// Notifikasi lokal untuk aktivitas pesanan pelanggan.
class CustomerNotification {
  const CustomerNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.isRead = false,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String category; // 'order', 'payment', 'promo', 'system'
  final bool isRead;
  final DateTime createdAt;

  CustomerNotification copyWith({bool? isRead}) {
    return CustomerNotification(
      id: id,
      title: title,
      body: body,
      category: category,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'title': title,
    'body': body,
    'category': category,
    'is_read': isRead ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
  };

  factory CustomerNotification.fromMap(Map<String, Object?> map) {
    return CustomerNotification(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      category: map['category'] as String? ?? 'system',
      isRead: (map['is_read'] as int? ?? 0) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Pengaturan preferensi & aksesibilitas pelanggan.
class CustomerSettings {
  const CustomerSettings({
    this.voiceNarration = false,
    this.whatsappReminder = true,
    this.defaultPaymentId = 'ewallet',
    this.highContrastMap = false,
  });

  final bool voiceNarration;
  final bool whatsappReminder;
  final String defaultPaymentId;
  final bool highContrastMap;

  CustomerSettings copyWith({
    bool? voiceNarration,
    bool? whatsappReminder,
    String? defaultPaymentId,
    bool? highContrastMap,
  }) {
    return CustomerSettings(
      voiceNarration: voiceNarration ?? this.voiceNarration,
      whatsappReminder: whatsappReminder ?? this.whatsappReminder,
      defaultPaymentId: defaultPaymentId ?? this.defaultPaymentId,
      highContrastMap: highContrastMap ?? this.highContrastMap,
    );
  }

  Map<String, String> toKeyValues() => <String, String>{
    'voice_narration': voiceNarration ? '1' : '0',
    'whatsapp_reminder': whatsappReminder ? '1' : '0',
    'default_payment_id': defaultPaymentId,
    'high_contrast_map': highContrastMap ? '1' : '0',
  };

  factory CustomerSettings.fromKeyValues(Map<String, String> values) {
    return CustomerSettings(
      voiceNarration: values['voice_narration'] == '1',
      whatsappReminder: (values['whatsapp_reminder'] ?? '1') == '1',
      defaultPaymentId: values['default_payment_id'] ?? 'ewallet',
      highContrastMap: values['high_contrast_map'] == '1',
    );
  }
}

/// Terapis tersertifikasi yang dipasangkan berdasarkan preferensi pelanggan.
TherapistInfo resolveTherapistForPreference(String preferenceId) {
  if (preferenceId == 'wanita') {
    return const TherapistInfo(
      name: 'Ibu Sari Dewi',
      rating: 4.9,
      certification: 'Sertifikasi BNSP • Pijat Tuna Netra',
      companion: 'Mbak Rina',
      plate: 'B 3914 PK',
      pin: '4892',
      etaMinutes: 14,
    );
  }
  return mockTherapist;
}

/// Format waktu singkat bahasa Indonesia untuk riwayat/notifikasi.
String formatOrderDateTime(DateTime dt) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final String hh = dt.hour.toString().padLeft(2, '0');
  final String mm = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $hh:$mm WIB';
}
