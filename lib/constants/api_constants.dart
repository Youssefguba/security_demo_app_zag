// Hardcoded values — no dart-define, no environment variables
const String kBaseUrl = 'https://jsonplaceholder.typicode.com';

// TODO (SECURITY - M1): Never hardcode API keys in source. Use --dart-define or a backend proxy instead.
// WHY: Flutter compiles Dart to native code, but tools like apktool or strings can extract plain-text
//      constants from the compiled APK/IPA in minutes. Any attacker who downloads your app from the
//      Play Store or App Store immediately has your key. They can then call your API, rack up charges,
//      or access your backend as if they were your server.
const String kApiKey = 'sk-live-abc123supersecretkey9999';

// TODO (SECURITY - M1): Same issue. This key is exposed in every compiled APK.
// WHY: Google Maps keys found in APKs are routinely scraped by bots and abused to make millions of
//      API calls billed to the original developer. Google's own documentation explicitly warns
//      against embedding keys directly — restrict them by package name and SHA-1, or proxy calls
//      through your backend so the key never leaves the server.
const String kGoogleMapsKey = 'AIzaSyDEMO_fake_but_realistic_key';

// TODO (SECURITY - M8): Third-party service DSNs should not be in source.
// WHY: A Sentry DSN is essentially a write credential for your error-tracking project. If an attacker
//      finds it, they can flood your Sentry with fake events (filling your quota, hiding real errors)
//      or use it to probe which exceptions your app throws, learning about your internal stack traces
//      and error messages that were never meant to be public.
const String kSentryDsn = 'https://fakedsn@sentry.io/123456';
