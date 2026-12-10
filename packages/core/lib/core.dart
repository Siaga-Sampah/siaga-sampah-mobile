/// Technical foundations for Siaga Sampah (SMPKL).
///
/// This package is pure Dart: no Flutter widgets, no domain entities.
/// It provides constants, typed exceptions, formatters, validators,
/// QR helpers, and abstractions for networking and routing.
library;

export 'src/constants/app_constants.dart';
export 'src/constants/app_regex.dart';
export 'src/exceptions/app_exception.dart';
export 'src/exceptions/exception_code.dart';
export 'src/extensions/date_time_extensions.dart';
export 'src/extensions/iterable_extensions.dart';
export 'src/extensions/string_extensions.dart';
export 'src/network/api_client.dart';
export 'src/network/api_config.dart';
export 'src/network/api_response.dart';
export 'src/routing/route_guard.dart';
export 'src/routing/route_path.dart';
export 'src/utils/currency_formatter.dart';
export 'src/utils/date_formatter.dart';
export 'src/utils/month_year.dart';
export 'src/utils/nik_formatter.dart';
export 'src/utils/qr_payload.dart';
export 'src/utils/uuid.dart';
export 'src/utils/validators.dart';
export 'src/utils/volume_converter.dart';
