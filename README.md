# PhotoCoach · Flutter client

PhotoCoach helps a photographer turn an idea into a practice session. A user can ask for composition ideas, generate a moodboard, work through tasks and submit a photo for feedback.

## Run locally

Use Flutter 3.32.4 (the CI version) with Dart 3.8.1 or a compatible Dart 3 release. Start the companion API separately. This repository contains the client only.

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

The default points to the host machine from an Android emulator. For a physical device, supply a reachable backend origin without a trailing slash. Rebuild after changing the value. Use test photos and a development account.

## Follow a request

| Interaction | Backend call | Client code |
| --- | --- | --- |
| Ask for guidance | POST /ai/chat | [ApiService](lib/services/api_service.dart) |
| Generate visual references | POST /moodboard/generate | [ApiService](lib/services/api_service.dart) |
| Create practice tasks | POST /ai/tasks | [ApiService](lib/services/api_service.dart) |
| Submit a photo | POST /analyze/feedback | [AnalyzeService](lib/services/analyze_service.dart) |

[main.dart](lib/main.dart) registers [providers](lib/state_management/providers.dart). Controllers manage screen state, services handle HTTP, and models map responses to Dart objects.

## Check the client

Run `flutter analyze` and `flutter test`. The original widget test is skipped. For a manual integration check, sign in, generate a task and upload a test photo. Verify that chat and photo requests reach the same configured host.
