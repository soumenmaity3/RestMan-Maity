// Haan! `monitoring_controller`-er ei 8 ta main job kon class/method perform kore, dekho:
//
// 1. **Add endpoint** → `MonitoringController.addEndpoint()`
// 2. **Delete endpoint** → `MonitoringController.deleteEndpoint()`
// 3. **Fetch endpoint list** → `EndpointRepository.getEndpoints()`
// 4. **Health check** → `HealthCheckService.check()` — actual implementation `HttpHealthCheckService.check()`
// 5. **Refresh all endpoints** → `MonitoringController.refreshAll()`
// 6. **Auto-monitoring timer** → `MonitoringController._restartTimer()`
// 7. **Monitoring settings** → `MonitoringController.setAutoMonitoring()`, `setInterval()`, `setTimeout()`, `setThemeMode()`
// 8. **UI update notification** → `MonitoringController._notify()` / `notifyListeners()`
//
// Ekta important distinction:
//
// `MonitoringController` sob kaj nijer hate kore na. Eta different class-er method call kore kaj-gulo coordinate kore.
//
// For example, health check-er request pathay `HttpHealthCheckService`, ar data save/load kore `EndpointRepository`.