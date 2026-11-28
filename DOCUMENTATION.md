# RestMan Maity - Codebase Architecture & Technical Reference

This document outlines the architecture, data models, state variables, key methods, and essential components of the **RestMan Maity** application. It serves as a comprehensive developer reference and highlights critical areas planned for future feature updates and persistence integration.

---

## 1. Domain & Data Models

### `EndPointModel`
- **File**: [`endpoint_card.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/features/monitoring/presentation/widgets/endpoint_card.dart)
- **Role**: Presentation layer data model representing an API endpoint on the Dashboard and Response Details screens.
- **Key Fields**:
  - `name` (`String`): Display title of the endpoint.
  - `url` (`String`): Full target URI (e.g., `https://api.example.com/v1/health`).
  - `status` (`EndpointStatus`): Enum (`online`, `offline`, `slow`, `checking`, `unknown`).
  - `responseTime` (`String`): Formatted latency string (e.g., `'142 ms'` or `'—'`).
  - `responseCode` (`String`): HTTP status code string (e.g., `'200'`, `'404'`, or `'—'`).
  - `lastCheck` (`DateTime`): Timestamp of the last check.
  - `requestMethod` (`String`): HTTP method label (`'GET'`, `'POST'`, etc.).
  - `statusColor` (`Color`): Dynamic color indicator based on status.
  - `responseBody` (`String?`): Optional formatted JSON or plain text body from the latest test check.
  - `responseHeaders` (`Map<String, String>?`): Key-value map of HTTP response headers.

### `MonitoredEndpointModel`
- **File**: [`monitored_endpoint_model.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/features/monitoring/domain/monitored_endpoint_model.dart)
- **Role**: Core domain model used for background monitoring, health checks, and local database persistence.
- **Key Methods**:
  - `copyWith({EndpointStatus? status})`: Returns an updated copy with modified status.
  - `withResult(HealthCheckResult result)`: Updates status, response time, status code, and timestamp from a `HealthCheckResult`.

### `ApiRequest` & `ApiResponse`
- **File**: [`api_request_service.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/core/network/api_request_service.dart)
- **Role**: Data transfer objects for executing HTTP requests and capturing detailed response metrics.
- **Key Properties**:
  - `ApiRequest.resolvedUri`: Merges query parameter list into the target URL.
  - `ApiResponse.isSuccess`: Evaluates if status code is in the 2xx/3xx range.
  - `ApiResponse.prettyBody`: Automatically indents JSON response strings.

### `EndpointDraft`
- **File**: [`api_request_service.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/core/network/api_request_service.dart)
- **Role**: Transfer object returned when popping `AddEndpointScreen` back to `DashboardScreen` after saving.

---

## 2. Core Network & Data Services

### `HttpApiRequestService`
- **File**: [`api_request_service.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/core/network/api_request_service.dart)
- **Role**: Handles network execution using `Dio`.
- **Key Methods**:
  - `send(ApiRequest request)`: Performs network calls, measures exact execution duration using `Stopwatch`, handles size limits via response stream listening, and converts exceptions into `ApiRequestException`.

### `InMemoryEndpointRepository`
- **File**: [`in_memory_endpoint_repository.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/features/monitoring/data/in_memory_endpoint_repository.dart)
- **Role**: Default non-persisted repository implementation of `EndpointRepository`. Starts empty by default.
- **Future Update Need**: Replace or wrap with Hive / SharedPreferences / SQLite persistent storage.

---

## 3. Presentation Layer & Screens

### `DashboardScreen`
- **File**: [`dashboard_screen.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/features/monitoring/presentation/screens/dashboard_screen.dart)
- **Role**: Main view displaying metric badges and monitored endpoint cards.
- **Key State Variables**:
  - `_endPoints` (`List<EndPointModel>`): Active list of monitored endpoints. Starts empty.
  - `_statusBadges` (Getter): Dynamically computes count of `Total`, `Online`, `Slow`, and `Offline` endpoints.
- **Key Methods**:
  - `_navigateToAddEndpoint()`: Navigates to `AddEndpointScreen`, awaits `EndpointDraft`, and appends new `EndPointModel` to `_endPoints`.
  - `_buildEmptyState()`: Renders the empty state card when `_endPoints.isEmpty`.
  - `Refresh All` Action: Updates `lastCheck` timestamps for all items.

### `AddEndpointScreen`
- **File**: [`add_endpoint_screen.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/features/monitoring/presentation/screens/add_endpoint_screen.dart)
- **Role**: Screen for configuring endpoint name, URL, query parameters, HTTP headers, and JSON body payload.
- **Key State Variables**:
  - `_name`, `_url`, `_body` (`TextEditingController`): Text field input controllers.
  - `_params`, `_headers` (`List<_KvRow>`): Dynamic list of key-value input rows.
  - `_method` (`HttpMethod`): Selected HTTP method (`GET`, `POST`, `PUT`, `DELETE`, etc.).
  - `_response` (`ApiResponse?`): Result of testing the endpoint live.
- **Key Methods**:
  - `_send()`: Sends a live test request using `HttpApiRequestService`.
  - `_save()`: Validates inputs, creates an `EndpointDraft`, and returns it to `DashboardScreen`.
  - `_KvEditor`: Renders parameter/header table with an empty state notice when `rows.isEmpty`.

### `ResponseDetailsScreen`
- **File**: [`response_details_screen.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/features/monitoring/presentation/screens/response_details_screen.dart)
- **Role**: Detailed view for inspecting an endpoint's metrics, response payload, and HTTP headers.
- **Key State Variables & Methods**:
  - `_extractData()`: Extracts properties from `widget.endpointModel` or `widget.endpoint`.
  - `_buildResponseInspector()`: Displays Body & Headers tabs with dedicated empty states when no data was received.
  - `_buildActionsRow()`: Triggers "Check Now" or opens `DeleteEndpointDialog`.

### `SettingScreen`
- **File**: [`setting_screen.dart`](file:///C:/Users/sm803/AndroidStudioProjects/Flutter/restman_maity/lib/features/monitoring/presentation/screens/setting_screen.dart)
- **Role**: Preferences view for auto-monitoring toggle, interval, timeout, and theme configuration.

---

## 4. Important Items to Update in the Future

The following table summarizes key modules, variables, and architectural enhancements planned for future iterations:

| Target Component / File | Current State | Future Enhancement / Update Needed |
| :--- | :--- | :--- |
| **Persistence (`EndpointRepository`)** | `InMemoryEndpointRepository` holds items in memory (lost on app exit). | Implement `HiveEndpointRepository` or `SharedPreferencesRepository` to persist endpoints across app launches. |
| **State Management (`Riverpod`)** | `DashboardScreen` manages local `_endPoints` list via `setState()`. | Wire `MonitoringController` or Riverpod `NotifierProvider<List<MonitoredEndpointModel>>` to centralize state across screens. |
| **Auto-Monitoring Service** | Background timer stub. | Implement active `Timer.periodic` or Flutter `WorkManager` background task to perform scheduled health checks and push downtime notifications. |
| **Metrics History & Analytics** | Stores only the single latest health check result. | Add a log history model (e.g. `List<HealthCheckResult>`) to display historical response latency charts and uptime trends. |
| **SSL / OAuth Authentication** | Basic HTTP headers supported. | Add specialized auth options (OAuth2 token refresh, API Key headers, SSL client certificate upload). |
