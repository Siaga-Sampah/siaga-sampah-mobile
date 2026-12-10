/// Indonesian date and time formatting without external dependencies.
abstract final class DateFormatter {
  static const List<String> monthShort = [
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

  static const List<String> monthLong = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> weekdayShort = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> weekdayLong = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// `27 Nov 2026`.
  static String formatDate(DateTime date) =>
      '${_twoDigits(date.day)} ${monthShort[date.month - 1]} ${date.year}';

  /// `27 Nov 2026 - 09.15 WIB`.
  static String formatDateTime(DateTime date) =>
      '${formatDate(date)} - ${formatTime(date)}';

  /// `09.15 WIB`.
  static String formatTime(DateTime date) =>
      '${_twoDigits(date.hour)}.${_twoDigits(date.minute)} WIB';

  /// `November 2026`.
  static String formatMonthYear(DateTime date) =>
      '${monthLong[date.month - 1]} ${date.year}';

  /// `Nov 2026`.
  static String formatMonthYearShort(DateTime date) =>
      '${monthShort[date.month - 1]} ${date.year}';

  /// `Jumat, 27 Nov 2026`.
  static String formatDayHeader(DateTime date) =>
      '${weekdayLong[date.weekday - 1]}, ${formatDate(date)}';

  /// `2026-11-27` for stable keys and mock IDs.
  static String formatIsoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${_twoDigits(date.month)}-${_twoDigits(date.day)}';

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
