import '../../models/app_role.dart';

/// Akun pengguna yang tersimpan di database auth (pelanggan maupun mitra).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    this.orgName = '',
  });

  final String id;
  final String name;

  /// Nomor HP kanonik: hanya digit, diawali `0` (mis. `081234567890`).
  final String phone;
  final AppRole role;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;
  final String orgName;

  /// Nomor HP untuk ditampilkan: `0812-3456-7890`.
  String get phonePretty {
    final String d = phone;
    if (d.length < 10) return d;
    return '${d.substring(0, 4)}-${d.substring(4, 8)}-${d.substring(8)}';
  }

  /// Inisial nama untuk avatar.
  String get initials {
    final List<String> parts = name
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  AuthUser copyWith({
    String? name,
    String? phone,
    AppRole? role,
    String? passwordHash,
    String? salt,
    String? orgName,
  }) {
    return AuthUser(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      createdAt: createdAt,
      orgName: orgName ?? this.orgName,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'name': name,
    'phone': phone,
    'org_name': orgName,
    'role': role.id,
    'password_hash': passwordHash,
    'salt': salt,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory AuthUser.fromMap(Map<String, Object?> map) {
    final String roleId = (map['role'] as String?) ?? AppRole.pelanggan.id;
    return AuthUser(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      orgName: (map['org_name'] as String?) ?? '',
      role: AppRole.values.firstWhere(
        (AppRole r) => r.id == roleId,
        orElse: () => AppRole.pelanggan,
      ),
      passwordHash: (map['password_hash'] as String?) ?? '',
      salt: (map['salt'] as String?) ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as int?) ?? 0,
      ),
    );
  }
}

/// Normalisasi nomor HP: buang non-digit, ubah awalan `62` / `8` menjadi `08`.
///
/// `+62 812-3456-7890`, `6281234567890`, `81234567890` → `081234567890`.
String normalizePhone(String raw) {
  String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('62')) {
    digits = '0${digits.substring(2)}';
  } else if (digits.startsWith('8')) {
    digits = '0$digits';
  } else if (digits.startsWith('0')) {
    // sudah kanonik
  }
  return digits;
}

/// Validasi nomor HP kanonik Indonesia: `08…` sepanjang 10–14 digit.
bool isValidPhone(String normalized) {
  return RegExp(r'^08\d{8,12}$').hasMatch(normalized);
}
