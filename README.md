# SecureVault — Security Teaching Demo App

> **This app is intentionally insecure. Do not ship.**

This Flutter app is a teaching tool for mobile security sessions. It demonstrates common OWASP Mobile Top 10 vulnerabilities in a realistic personal-notes app context.

## Purpose

Each insecure implementation is marked with a `// TODO (SECURITY - Mx):` comment. The instructor walks students through finding and fixing each one during the session.

## OWASP Issues Covered

| # | OWASP | Location | Issue |
|---|-------|----------|-------|
| 1 | M1 | `constants/api_constants.dart` | Hardcoded API keys |
| 2 | M3 | `screens/login_screen.dart` | No input validation, no login spam guard |
| 3 | M3 | `screens/profile_screen.dart` | Destructive action with no re-authentication |
| 4 | M4 | `services/notes_service.dart` | No input sanitization, no timeout, no response validation |
| 5 | M5 | `main.dart` | `badCertificateCallback` disables all TLS validation |
| 6 | M5 | `services/auth_service.dart` | No certificate pinning |
| 7 | M6 | `services/storage_service.dart` | PII stored unencrypted |
| 8 | M6 | `screens/profile_screen.dart` | Raw user object displayed on screen |
| 9 | M7 | `main.dart` | No build obfuscation |
| 10 | M7 | `screens/home_screen.dart` | No screenshot prevention |
| 11 | M8 | `services/auth_service.dart` | Token logged to console |
| 12 | M8 | `screens/home_screen.dart` | Token displayed in UI, `print()` in production |
| 13 | M8 | `screens/profile_screen.dart` | Permissions requested on init, not on demand |
| 14 | M8 | `screens/login_screen.dart` | Password shown in plain text |
| 15 | M9 | `services/storage_service.dart` | Token and password in SharedPreferences |
| 16 | M10 | `services/storage_service.dart` | Password stored locally (never do this) |

## Running the App

```bash
flutter pub get
flutter run
```

## Teaching Order

Fix the TODOs in the order listed in the plan (main.dart → constants → storage → auth → login → notes → home → profile).
