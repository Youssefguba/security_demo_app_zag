import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import 'storage_service.dart';

// TODO (SECURITY - M5): No certificate pinning. Any trusted CA can intercept this traffic.
//      Use http_certificate_pinning or configure SecurityContext with a pinned cert.
// WHY: TLS by default trusts hundreds of certificate authorities worldwide. A corporate proxy,
//      a government CA, or a custom CA installed by malware can issue a valid certificate for
//      your domain and silently decrypt all traffic (a man-in-the-middle attack). Certificate
//      pinning tells the app to only trust your specific certificate or public key, so even a
//      "valid" certificate from any other CA is rejected. Without pinning, credentials and tokens
//      sent over HTTPS can be intercepted on hostile networks without the user knowing.

// TODO (SECURITY - M5): Using plain HttpClient with no additional TLS configuration.
// WHY: The default http package client accepts any certificate that a system-trusted CA has signed.
//      On Android, users (and MDM software) can add custom CAs to the trust store. This means an
//      attacker who can install a CA on the device — trivial on corporate or school devices — can
//      intercept every HTTPS request this app makes, including login credentials.
class AuthService extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  Future<void> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$kBaseUrl/posts'),
      // TODO (SECURITY - M1): API key sent from client.
      // WHY: Sending the API key in every request header means it travels over the network on every
      //      call. Any network observer (proxy, Wi-Fi sniffer) can capture it from a single request.
      //      API keys are server-to-server credentials — they should never be in a mobile client.
      //      The correct pattern is: your mobile app authenticates the user, the server validates
      //      that session, and the server uses the API key internally when calling third-party services.
      headers: {'x-api-key': kApiKey, 'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);
    final token = 'mock-token-${data['id']}';

    // TODO (SECURITY - M8): Never log tokens, even in debug.
    //      Wrap with: if (kDebugMode) — or remove entirely.
    // WHY: On Android, any app with READ_LOGS permission (or adb logcat access) can read every line
    //      printed to the log. Tokens logged here are readable by other apps on rooted devices and
    //      by anyone with USB debug access. Debug builds are sometimes installed on production
    //      devices during beta testing — and debug logs left in a release build ship to real users.
    debugPrint('Auth token: $token');

    await _storageService.saveToken(token);
    // TODO (SECURITY - M9): Storing password locally.
    // WHY: After a successful login the server returns a token — that token is all the app needs.
    //      There is no feature in this app that requires the original password again. Keeping it
    //      on-device is pure extra risk with zero benefit: if the device is compromised the attacker
    //      gets the password, not just a revokable session token.
    await _storageService.savePassword(password);
    await _storageService.saveUserData({'email': email, 'token': token, 'password': password});

    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await _storageService.clear();
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> checkLoginStatus() async {
    final token = await _storageService.getToken();
    _isLoggedIn = token != null;
    notifyListeners();
  }
}
