// An API endpoint the user monitors. Immutable.
import 'endpoint_status.dart';
import 'health_check_service.dart';

class MonitoredEndpointModel {
  const MonitoredEndpointModel({
    required this.id,
    required this.name,
    required this.url,
    this.status = EndpointStatus.unknown,
    this.responseTimeMs,
    this.statusCode,
    this.lastChecked,
    this.isSample = false,
  });

  final String id;
  final String name;
  final String url;
  final EndpointStatus status;
  final int? responseTimeMs;
  final int? statusCode;
  final DateTime? lastChecked;

  /// True for preview data that did not come from a real health check.
  final bool isSample;

  /// Returns a copy with a new status; measurements are kept as they are.
  MonitoredEndpointModel copyWith({EndpointStatus? status}) => MonitoredEndpointModel(
        id: id,
        name: name,
        url: url,
        status: status ?? this.status,
        responseTimeMs: responseTimeMs,
        statusCode: statusCode,
        lastChecked: lastChecked,
        isSample: isSample,
      );

  /// Returns a copy holding a real check result (so no longer sample data).
  MonitoredEndpointModel withResult(HealthCheckResult result) => MonitoredEndpointModel(
        id: id,
        name: name,
        url: url,
        status: result.status,
        responseTimeMs: result.responseTimeMs,
        statusCode: result.statusCode,
        lastChecked: result.checkedAt,
      );
}
