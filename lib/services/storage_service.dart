import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// TODO (SECURITY - M9): SharedPreferences is stored as plain XML on disk.
//      Replace with flutter_secure_storage for any sensitive value.
// WHY: On Android, SharedPreferences files live in /data/data/<package>/shared_prefs/ as readable XML.
//      On a rooted device — or via an ADB backup on older Android versions — any app or attacker
//      with file-system access can open that XML file in a text editor and read every value.
//      flutter_secure_storage encrypts values using the Android Keystore / iOS Keychain, which are
//      hardware-backed and inaccessible even with root.
class StorageService {
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    // TODO (SECURITY - M9): Token stored in plain SharedPreferences.
    //      Switch to: await _secureStorage.write(key: 'auth_token', value: token);
    // WHY: An auth token is the same as a logged-in session. Whoever holds it can call your API as
    //      the user — read their notes, delete their account, change their email. Storing it in plain
    //      SharedPreferences means it survives a backup and is readable without any code.
    await prefs.setString('auth_token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    // TODO (SECURITY - M9): Token read from plain SharedPreferences.
    // WHY: Even if you fixed the write side, reading from the same insecure location means a malicious
    //      app sharing the same device (or a backup extraction) can race to read the token before
    //      your app does. The fix must be applied symmetrically on both read and write.
    return prefs.getString('auth_token');
  }

  Future<void> savePassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    // TODO (SECURITY - M9 + M10): Password stored in plain text.
    //      Passwords should NEVER be stored on device. Use server-side hashing only.
    // WHY: Passwords are reused across services. If your app stores the password and the device is
    //      compromised, the attacker now has the user's credentials for potentially dozens of other
    //      accounts. Unlike a token, a password cannot be revoked — the user must change it everywhere.
    //      There is no valid reason to store a plaintext password on-device; the server should handle
    //      authentication and issue a short-lived token instead.
    await prefs.setString('user_password', password);
  }

  Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    // TODO (SECURITY - M6): Full user object (including PII) stored unencrypted.
    // WHY: The user object here contains the email, token, and password. Storing the entire object
    //      "just in case" violates the principle of data minimisation — only store what the app
    //      genuinely needs to function. Each extra field is additional liability: a data breach or
    //      a backup extraction exposes more information than necessary. Store only the fields the
    //      UI actually renders, and never include credentials in a user-data blob.
    await prefs.setString('user_data', jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('user_data');
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
