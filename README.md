# Sora

Sora is a Flutter mobile app for managing your developer profile, linking coding and social platforms, and discovering other developers.

## Features

- **Authentication:** Sign up, log in, and persist sessions.
- **Developer Profile:** View and edit your bio, location, website, avatar, and platform links (GitHub, LeetCode, Codeforces, LinkedIn, Portfolio).
- **Developer Search:** Search users by username, name, or bio and view their public profiles.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`Dart ^3.12.2`)
- A running Sora backend API
- Android/iOS device or emulator

## Quick Start

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Create a `.env` file in the project root with your backend API URL (optional; defaults to `http://localhost:8080/api/v1`):
   ```env
   BASE_URL=http://<your-backend-host>:8080/api/v1
   ```

3. Run the app:
   ```bash
   flutter run --dart-define-from-file=.env
   ```

## Testing & Analysis

```bash
flutter analyze
flutter test
```

## Troubleshooting

- **Android `INSTALL_FAILED_VERIFICATION_FAILURE`:** Keep your device unlocked during `flutter run` and approve the USB installation prompt, or disable **Verify apps over USB** in Developer Options.
- **Localhost backend on Android:** Either use your machine's LAN IP in `.env` or forward the port with `adb reverse tcp:8080 tcp:8080`.
