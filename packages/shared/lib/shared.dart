/// Shared domain models, repository contracts, seeded mock data, and
/// Riverpod providers for the Siaga Sampah apps.
library;

// Models.
export 'src/models/analytics.dart';
export 'src/models/area.dart';
export 'src/models/cash_handover.dart';
export 'src/models/collection_scan.dart';
export 'src/models/dues_payment.dart';
export 'src/models/enums.dart';
export 'src/models/payment_receipt.dart';
export 'src/models/pickup_request.dart';
export 'src/models/user_profile.dart';

// Repository contracts.
export 'src/repositories/analytics_repository.dart';
export 'src/repositories/area_repository.dart';
export 'src/repositories/auth_repository.dart';
export 'src/repositories/cash_handover_repository.dart';
export 'src/repositories/collection_scan_repository.dart';
export 'src/repositories/dues_repository.dart';
export 'src/repositories/pickup_request_repository.dart';
export 'src/repositories/resident_repository.dart';

// Mock data layer.
export 'src/data/mock_analytics_repository.dart';
export 'src/data/mock_area_repository.dart';
export 'src/data/mock_auth_repository.dart';
export 'src/data/mock_behavior_config.dart';
export 'src/data/mock_cash_handover_repository.dart';
export 'src/data/mock_collection_scan_repository.dart';
export 'src/data/mock_data_source.dart';
export 'src/data/mock_dues_repository.dart';
export 'src/data/mock_pickup_request_repository.dart';
export 'src/data/mock_resident_repository.dart';

// Services and policies.
export 'src/services/pickup_policy.dart';
export 'src/services/receipt_builder.dart';

// Riverpod providers.
export 'src/providers/repository_providers.dart';
