
import 'monitored_endpoint_model.dart';

abstract interface class EndpointRepository {
  Future<List<MonitoredEndpointModel>> getEndpoints();
  Future<void> saveEndpoints(List<MonitoredEndpointModel> endpoints);
}
