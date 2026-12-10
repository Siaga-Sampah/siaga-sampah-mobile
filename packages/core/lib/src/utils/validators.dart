import '../constants/app_regex.dart';

/// Reusable form validators.
///
/// Each method returns `null` when valid, or an Indonesian user-facing message
/// when invalid.
abstract final class Validators {
  static const int minPasswordLength = 8;

  static String? required(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName wajib diisi.';
    return null;
  }

  static String? nik(String? value) {
    final digits = value?.replaceAll(AppRegex.whitespace, '') ?? '';
    if (digits.isEmpty) return 'NIK wajib diisi.';
    if (!AppRegex.nik.hasMatch(digits)) {
      return 'NIK harus terdiri dari 16 digit angka.';
    }
    return null;
  }

  static String? phone(String? value) {
    final normalized = value?.replaceAll(AppRegex.whitespace, '') ?? '';
    if (normalized.isEmpty) return 'Nomor HP wajib diisi.';
    if (!AppRegex.phone.hasMatch(normalized)) return 'Nomor HP tidak valid.';
    return null;
  }

  static String? email(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return 'Email wajib diisi.';
    if (!AppRegex.email.hasMatch(normalized)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? password(String? value) {
    final normalized = value ?? '';
    if (normalized.isEmpty) return 'Password wajib diisi.';
    if (normalized.length < minPasswordLength) {
      return 'Password minimal $minPasswordLength karakter.';
    }
    return null;
  }

  /// Enforces the H-1 pickup rule: the selected date must be at least tomorrow.
  static String? pickupDate(DateTime? value, {required DateTime today}) {
    if (value == null) return 'Tanggal pengambilan wajib diisi.';
    final selected = DateTime(value.year, value.month, value.day);
    final minimum = DateTime(
      today.year,
      today.month,
      today.day,
    ).add(const Duration(days: 1));
    if (selected.isBefore(minimum)) {
      return 'Tanggal pengambilan minimal H-1 (besok).';
    }
    return null;
  }

  /// Enforces the max-requests-per-day quota for one RT.
  static String? pickupQuota({
    required int existingCount,
    required int maxPerDay,
  }) {
    if (maxPerDay <= 0) {
      return 'Kuota pengajuan harian tidak tersedia.';
    }
    if (existingCount >= maxPerDay) {
      return 'Kuota pengajuan untuk tanggal ini sudah penuh '
          '($existingCount/$maxPerDay).';
    }
    return null;
  }

  static String? positiveNumber(num? value, {String fieldName = 'Nilai'}) {
    if (value == null) return '$fieldName wajib diisi.';
    if (value <= 0) return '$fieldName harus lebih dari 0.';
    return null;
  }
}
