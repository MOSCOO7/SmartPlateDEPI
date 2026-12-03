# SmartPlate — Networking Module

**Developer:** Mohamed Hesham Ismail Ibrahim

**Branch:** feature/dio-networking

## Overview

The networking module provides a shared Dio HTTP client for SmartPlate, including secure API authentication, automatic retries, friendly error handling, debug-only logging, and external food database services.

## Features

- Shared Dio client using Riverpod dependency injection.
- Connection timeout of 15 seconds.
- Receive timeout of 30 seconds.
- Send timeout of 15 seconds.
- Secure Gemini API key authentication.
- Maximum of three retries with exponential backoff.
- Sensitive information masked in debug logs.
- USDA FoodData Central integration.
- Open Food Facts integration.
- User-friendly network and API errors.

## Folder Structure

```text
lib/logic/network/
├── api_client.dart
├── api_exceptions.dart
├── network_providers.dart
├── interceptors/
│   ├── auth_interceptor.dart
│   ├── retry_interceptor.dart
│   └── logging_interceptor.dart
└── services/
    ├── usda_service.dart
    └── open_food_facts_service.dart
```

## Using the Shared Dio Client

Import the networking providers:

```dart
import 'package:smartplate/logic/network/network_providers.dart';
```

Access the shared client through Riverpod:

```dart
final apiClient = ref.read(apiClientProvider);
final dio = apiClient.dio;
```

Use this client instead of creating unnecessary Dio instances.

## Gemini Authentication

The Gemini API key is managed using the existing ApiKeyStore implementation.

Secure storage key:

```text
ai_api_key_gemini
```

The authentication interceptor automatically retrieves the saved key and attaches it to HTTPS requests targeting the official Gemini API host.

The Gemini key is not attached to USDA, Open Food Facts, or unrelated hosts.

Redirects are disabled for authenticated Gemini requests.

## Retry Policy

Eligible requests are retried up to three times after the original attempt.

| Retry | Delay |
|---|---|
| First | 500 ms |
| Second | 1 second |
| Third | 2 seconds |

Retries apply to eligible connection failures, timeouts, and HTTP 5xx responses.

GET and HEAD requests are eligible by default. Other requests must explicitly opt in.

Gemini meal generation opts into retries.

HTTP 429 quota errors, authentication errors, and cancelled requests are not retried.

AI generation retries may consume additional API quota if an earlier request was processed but its response was lost.

## USDA Food Search

```dart
final service = ref.read(usdaServiceProvider);

final results = await service.searchFoods(
  'Apple',
  pageSize: 10,
);
```

The service returns a list of food records containing the available USDA data.

The default USDA key is DEMO_KEY, which has limited usage.

A separate USDA API key can be supplied using the USDA_API_KEY Dart environment definition.

## Open Food Facts Search

```dart
final service = ref.read(openFoodFactsServiceProvider);

final results = await service.searchFoods(
  'Chocolate Milk',
  pageSize: 10,
);
```

The service returns product records containing available information such as product names, brands, nutritional values, serving sizes, and image URLs.

## Error Handling

The networking module provides friendly error messages for:

- No internet connection.
- Connection timeouts.
- Missing AI API keys.
- Invalid or unauthorized AI API keys.
- Secure storage failures.
- API quota limits.
- Server failures.
- Cancelled requests.
- Unexpected errors.

## Security

- AI API keys are stored using Flutter Secure Storage.
- Sensitive header and query parameter values are masked.
- Request and response bodies are not logged by the networking logger.
- Networking logs are enabled only in debug mode.
- Personal API keys must never be hardcoded or committed.

## Testing

Run all automated tests:

```powershell
flutter test
```

Run networking tests only:

```powershell
flutter test test/network
```

Run live food API tests:

```powershell
flutter test tool/live_network_test.dart --timeout 3m
```

Run live Gemini tests after securely configuring the GEMINI_API_KEY environment variable:

```powershell
flutter test tool/gemini_live_test.dart --timeout 3m
```

## Verified Results

| Test category | Result |
|---|---|
| Full automated test suite | 133/133 passed |
| Networking-specific tests | 102/102 passed |
| Live Gemini tests | 5/5 passed before final retry changes |
| Live food API checks | 2/2 passed |
| Networking static analysis | No issues |
| Android application build and launch | Successful |

## Known Limitations and Integration Notes

- Live Gemini meal parsing succeeded using gemini-3.5-flash-lite.
- The existing production model, gemini-3.8-flash, returned HTTP 503 and timeout errors during live testing.
- The production model remains unchanged pending discussion with the AI parser developer.
- Live Gemini tests use an in-memory key store rather than Android secure storage.
- Actual device secure storage behavior requires additional integration testing.
- Food search services are ready for integration with the food search interface.
- Google sign-in was not fully tested.
- External API availability and quotas may affect live test results.

## Team Integration

The AI parser and API key tester are connected to the shared networking client through Riverpod providers.

Food search developers should use usdaServiceProvider and openFoodFactsServiceProvider rather than creating separate HTTP clients.

The networking module is designed to be reusable, maintainable, and independent of the application's UI.