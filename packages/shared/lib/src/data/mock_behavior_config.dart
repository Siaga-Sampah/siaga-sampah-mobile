import 'package:core/core.dart';

/// Latency and optional error injection for mock repositories.
final class MockBehaviorConfig {
  const MockBehaviorConfig({
    this.latency = AppConstants.defaultMockLatency,
    this.error,
  });

  /// Deterministic configuration for tests and integration harnesses.
  const MockBehaviorConfig.zero() : latency = Duration.zero, error = null;

  final Duration latency;

  /// When set, every simulated request throws this error.
  final AppException? error;

  Future<void> simulate() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    final injected = error;
    if (injected != null) throw injected;
  }
}
