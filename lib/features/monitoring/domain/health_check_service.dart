
import 'endpoint_status.dart';

/// Outcome of one health check.
class HealthCheckResult {
  const HealthCheckResult({
    required this.status,
    required this.checkedAt,
    this.responseTimeMs,
    this.statusCode,
  });

  final EndpointStatus status;
  final DateTime checkedAt;
  final int? responseTimeMs;
  final int? statusCode;
}

/// Contract for anything that can check an endpoint (plain HTTP today,
/// Dio or a backend later). Implementations must not throw.
abstract interface class HealthCheckService {
  Future<HealthCheckResult> check(String url, {required Duration timeout});
}
