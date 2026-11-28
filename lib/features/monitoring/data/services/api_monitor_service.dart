

import '../../domain/endpoint_repository.dart';
import '../../domain/monitored_endpoint_model.dart';

/// Keeps endpoints in memory.
class InMemoryEndpointRepository implements EndpointRepository {
  InMemoryEndpointRepository({List<MonitoredEndpointModel>? seed})
      : _endpoints = seed ?? [];

  List<MonitoredEndpointModel> _endpoints;

  @override
  Future<List<MonitoredEndpointModel>> getEndpoints() async => List.of(_endpoints);

  @override
  Future<void> saveEndpoints(List<MonitoredEndpointModel> endpoints) async {
    _endpoints = List.of(endpoints);
  }
}

