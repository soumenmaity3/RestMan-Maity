# ⚡ RestMan Maity — API Request & Monitoring Workspace

<p align="center">
  <b>A Flutter app for composing HTTP requests, testing APIs, and inspecting endpoint responses from one clean dashboard.</b>
</p>

<p align="center">
  <a href="https://restman-maity.web.app/"><img src="https://img.shields.io/badge/🚀%20Open%20Live%20App-restman--maity.web.app-2563EB?style=for-the-badge" alt="Open the live RestMan Maity app" /></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-App-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/HTTP-Dio-6C47FF?style=for-the-badge" alt="Dio HTTP client" />
  <img src="https://img.shields.io/badge/Platforms-Flutter%20targets-16A34A?style=for-the-badge" alt="Flutter platform targets" />
</p>

<p align="center">
  <a href="https://restman-maity.web.app/"><b>🌐 Try the hosted app</b></a>
</p>

---

## 📋 Table of Contents

- [🌟 Overview](#-overview)
- [🚀 Features](#-features)
- [🧭 Application Screens](#-application-screens)
- [🔄 Request Workflow](#-request-workflow)
- [🏗️ Technical Architecture](#️-technical-architecture)
- [📂 Project Structure](#-project-structure)
- [🛠️ Technology Stack](#️-technology-stack)
- [⚙️ Getting Started](#️-getting-started)
- [⚠️ Current Limitations](#️-current-limitations)
- [🗺️ Future Development](#️-future-development)

---

## 🌟 Overview

**RestMan Maity** is a lightweight API request tester and endpoint dashboard built with Flutter. It lets you configure and send HTTP requests, inspect response data, and keep a visual list of endpoints during your current app session.

The web app is hosted at **[restman-maity.web.app](https://restman-maity.web.app/)**. When using the browser version, the target API must allow requests from the hosted app's origin through its CORS policy.

---

## 🚀 Features

### 🧪 Flexible HTTP Request Builder

- Configure endpoints using `http://` or `https://` URLs.
- Select `GET`, `POST`, `PUT`, `PATCH`, `DELETE`, `HEAD`, or `OPTIONS`.
- Add query parameters and request headers as editable key/value rows.
- Enable or disable individual parameter and header rows.
- Add request bodies for methods that support a body.
- Use JSON body formatting, body templates, JSON header defaults, and header presets in the request editor.
- Get a suggested endpoint name based on the selected method and URL; customize the name before saving.

### ⚡ Send and Inspect Requests

- Test a request before saving the endpoint.
- View the HTTP status code, response reason, elapsed time, and response size.
- Inspect response body and headers in separate views.
- Automatically pretty-print valid JSON while leaving non-JSON response text readable as returned.
- Copy response content or headers from the response inspector.
- See readable errors for common network, timeout, and secure-connection failures.
- Inspect HTTP error responses such as `404` and `500` as normal responses, including their body and headers.

### 📊 Endpoint Dashboard

- View saved endpoint cards with name, URL, method, status, response time, status code, and last-check time.
- See summary counts for total, online, slow, and offline endpoints.
- Open endpoint details to inspect results, run a live check, edit, or delete an endpoint.
- Confirm before deleting an endpoint.
- Use responsive layouts designed for narrow and wide screens.

### 🎨 Settings and Appearance

- Settings screen provides controls for auto-monitoring, interval, request timeout, theme mode, downtime alerts, and sound alerts.
- Reset settings to their displayed defaults and view app information.
- Light and dark theme definitions are included; the app currently starts using the system theme.

---

## 🧭 Application Screens

| Screen | Purpose |
| --- | --- |
| **Dashboard** | Shows endpoint cards, health summary counts, settings navigation, and the add endpoint action. |
| **Add Endpoint** | Builds a request, sends a test, previews the response, and returns a new endpoint draft when saved. |
| **Response Details** | Shows endpoint metrics and response body/headers; provides live check, edit, copy, and delete actions. |
| **Edit Endpoint** | Lets you modify endpoint request details and test the updated request. |
| **Settings** | Presents monitoring, appearance, alerts, reset, and About controls. |

---

## 🔄 Request Workflow

```text
Dashboard
   │
   ├── Add Endpoint
   │      ├── Configure method, URL, parameters, headers, and body
   │      ├── Test Request ──► Inspect response or error
   │      └── Save ──────────► EndpointDraft
   │                              │
   └──────────────────────────────┴──► Endpoint card
                                          ├── Details / live check
                                          ├── Edit
                                          └── Delete
```

When an endpoint is first saved, the dashboard uses its latest test response to set the initial status:

| Check result | Displayed status |
| --- | --- |
| HTTP `2xx`/`3xx`, response time up to 1,000 ms | 🟢 Online |
| HTTP `2xx`/`3xx`, response time greater than 1,000 ms | 🟡 Slow |
| HTTP response outside `2xx`/`3xx` | 🔴 Offline |
| No test response yet | ⚪ Unknown |

---

## 🏗️ Technical Architecture

The codebase is arranged by feature, with shared networking and app configuration in `core/`. The visible screens currently own most of their state directly. Domain models and repository/service interfaces are present as groundwork for a more integrated monitoring architecture.

```mermaid
flowchart LR
    UI[Flutter Screens] --> Request[ApiRequest]
    Request --> Service[HttpApiRequestService]
    Service --> Dio[Dio HTTP Client]
    Dio --> API[Target API]
    API --> Response[ApiResponse]
    Response --> UI
    UI --> Draft[EndpointDraft]
    Draft --> Dashboard[Dashboard Endpoint Cards]
```

### 🖥️ Presentation Layer

- `lib/main.dart` initializes the Flutter app and opens the dashboard.
- Screens under `lib/features/monitoring/presentation/screens/` implement dashboard, request editing, response details, and settings.
- Reusable cards, badges, summary components, and deletion UI live under `presentation/widgets/`.
- The app is wrapped in Riverpod's `ProviderScope`, but endpoint state in the current screens is not managed through Riverpod providers.

### 🌐 HTTP Request Layer

- `lib/core/network/api_request_service.dart` defines HTTP methods, `ApiRequest`, `ApiResponse`, `EndpointDraft`, and JSON formatting helpers.
- `ApiRequest.resolvedUri` combines query parameters from the URL with the extra parameter rows.
- `lib/core/network/dio_client.dart` sends requests using Dio, measures elapsed time, reads the response stream, and normalizes common transport errors.
- Response status codes from `200` through `399` count as successful in `ApiResponse.isSuccess`.
- The response body is capped at **1 MiB** by the service; `ApiResponse.truncated` indicates when the limit was reached.

### 🧩 Monitoring Domain and Data

- `lib/features/monitoring/domain/` defines endpoint/settings models, endpoint status values, repository and health-check interfaces, and health-check results.
- `lib/features/monitoring/data/` contains an in-memory endpoint repository and an HTTP health-check service implementation.
- `lib/features/monitoring/application/monitoring_controller.dart` currently contains placeholder notes and duplicated code; it is not wired up as the active screen controller.
- `lib/storage/local_storage_service.dart` is storage groundwork. The active dashboard and settings screens do not currently use it to persist data.

### 📦 Core Models

| Model | Responsibility |
| --- | --- |
| `ApiRequest` | Request method, URL, query parameters, headers, body, and timeout. |
| `ApiResponse` | HTTP status/reason, duration, response size, headers/body, and truncation state. |
| `EndpointDraft` | Transfers a configured endpoint and optional test response from the add screen to the dashboard. |
| `MonitoredEndpointModel` | Domain representation of an endpoint and its latest health-check result. |
| `EndpointStatus` | Status values: `online`, `offline`, `slow`, `checking`, and `unknown`. |
| `AppSettings` | Monitoring, timeout, and theme preference model. |

---

## 📂 Project Structure

```text
lib/
├── main.dart                         # App entry point and theme setup
├── core/
│   ├── constants/                    # Colors, themes, defaults, spacing
│   ├── network/                      # HTTP request and response handling
│   └── utils/                        # URL validation helpers
├── features/
│   └── monitoring/
│       ├── application/              # Monitoring coordination groundwork
│       ├── data/                     # In-memory repository and HTTP checker
│       ├── domain/                   # Models, statuses, service contracts
│       └── presentation/
│           ├── screens/              # Dashboard, editor, details, settings
│           └── widgets/              # Reusable UI components
└── storage/                          # Local storage groundwork
```

The repository includes Flutter platform folders for Android, iOS, web, Windows, macOS, and Linux. The published hosted app is the web build.

---

## 🛠️ Technology Stack

| Technology / Package | Role |
| --- | --- |
| **Flutter** | Cross-platform UI framework. |
| **Dart** | Application programming language. |
| **Dio** | HTTP client used to send API requests. |
| **Riverpod** | State-management dependency; provider-based endpoint state is not currently connected to the screens. |
| **Shared Preferences / Drift** | Storage dependencies included in the project; persistent endpoint storage is not currently wired into the dashboard. |
| **Window Manager** | Desktop window sizing and behavior. |
| **Google Fonts** | Font package dependency. |
| **UUID** | Unique identifier package dependency. |

---

## ⚙️ Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) compatible with the constraints in `pubspec.yaml`.
- Android Studio or VS Code with Flutter and Dart tooling for development.
- Platform-specific toolchains for the target platform (for example, Xcode for iOS or Visual Studio for Windows desktop).

### Install and run

```bash
git clone <your-repository-url>
cd restman_maity
flutter pub get
flutter run
```

### Build for web

```bash
flutter build web
```

The app can also be run on supported Flutter desktop and mobile targets when their platform toolchains are installed.

---

## ⚠️ Current Limitations

| Area | Current behavior |
| --- | --- |
| **Endpoint persistence** | Dashboard endpoint cards live in screen state and are cleared when the app restarts. The in-memory repository is not connected to the dashboard. |
| **Refresh All** | Updates displayed timestamps but does not send health-check requests. |
| **Automatic monitoring** | Settings controls are local UI state; there is no connected periodic/background check loop. |
| **Notifications** | Downtime and sound alert switches do not trigger system notifications or audio. |
| **Theme setting** | The settings selector changes its own local state; the app theme remains configured to follow the system. |
| **Saved request configuration** | Dashboard cards retain name, URL, method, and last response data, but not the full original query/header/body configuration. Editing may not restore every field. |
| **Monitoring architecture** | Repository/service contracts exist, but active screens use local state and call the request service directly. |
| **Browser CORS** | The browser may block calls to APIs that do not allow the hosted app's origin. |

---

## 🗺️ Future Development

- Connect endpoint screens to a shared monitoring controller and repository.
- Persist endpoints and preferences between app sessions.
- Add scheduled health checks that update dashboard statuses from real results.
- Add downtime notifications and response history with uptime/latency charts.
- Preserve the complete request configuration when saving and editing endpoints.
- Add authentication helpers such as API keys and OAuth flows.

---

<p align="center">
  <b>Built with Flutter · <a href="https://restman-maity.web.app/">Launch RestMan Maity →</a></b>
</p>
