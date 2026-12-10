/// Application-wide technical constants.
///
/// Business rules (quota limits, dues amounts, status transitions) belong in
/// `packages/shared`, not here.
abstract final class AppConstants {
  /// Human-readable application name.
  static const String appName = 'Siaga Sampah';

  /// Short application name used in compact UI.
  static const String appShortName = 'SMPKL';

  /// Default simulated latency for mock repositories.
  static const Duration defaultMockLatency = Duration(milliseconds: 300);

  /// Latency used by deterministic tests.
  static const Duration zeroLatency = Duration.zero;

  /// Indonesian locale identifier used by formatters and future `intl` setup.
  static const String localeId = 'id_ID';

  /// Timezone label shown in UI timestamps.
  static const String timezoneLabel = 'WIB';
}
