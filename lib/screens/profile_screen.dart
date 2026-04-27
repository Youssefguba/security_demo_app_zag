import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final StorageService _storageService = StorageService();
  Map<String, dynamic> _userData = {};

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // TODO (SECURITY - M8): Requesting all permissions on init — not on demand.
    //      Request permissions only when the feature that needs them is triggered.
    // WHY: Asking for multiple permissions the moment a screen opens is a pattern users distrust —
    //      and for good reason. The OS permission dialog gives no context about why the app needs
    //      the permission right now, so users either deny everything or grant blindly. Both outcomes
    //      are bad. The correct pattern is "just-in-time" requesting: ask for camera when the user
    //      taps the camera button, not before. This also means unused permissions (like location
    //      below) are never requested at all, reducing your app's attack surface.
    _requestAllPermissions();
  }

  Future<void> _loadUserData() async {
    final data = await _storageService.getUserData();
    setState(() => _userData = data ?? {'name': 'Demo User', 'email': 'user@example.com'});
  }

  Future<void> _requestAllPermissions() async {
    // TODO (SECURITY - M8): Camera only needed for profile photo — request on tap, not on load.
    // WHY: Requesting camera permission on screen load means the dialog appears before the user
    //      has even seen the camera button. They have no idea why the app needs the camera.
    //      If they deny it, the app has no way to ask again without sending them to Settings.
    //      Request the permission inside the onPressed callback of the "Change Photo" button,
    //      immediately before launching the image picker. The user then has full context.
    await Permission.camera.request();
    await Permission.photos.request();
    // TODO (SECURITY - M8): Location is not used anywhere in this screen. Remove.
    // WHY: Requesting a permission the app never uses is a red flag that erodes user trust and
    //      will trigger rejections during Play Store and App Store reviews. More importantly,
    //      if the permission is granted and the app is later compromised, the attacker gains
    //      access to a capability that was never needed. Remove any permission request that does
    //      not have a direct, visible feature behind it.
    await Permission.location.request();
  }

  Future<void> _deleteAccount() async {
    // TODO (SECURITY - M3): No confirmation dialog, no re-authentication before destructive action.
    //      Require password or biometric confirmation before account deletion.
    // WHY: Account deletion is irreversible. Without a confirmation step, a single accidental tap
    //      permanently destroys the user's data. Without re-authentication (password or biometric),
    //      anyone who picks up an unlocked phone can delete the account in two taps. Best practice:
    //      show a confirmation dialog ("Are you sure?"), then require the user to re-enter their
    //      password or pass a biometric check (local_auth package) before proceeding.
    await context.read<AuthService>().logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
            const SizedBox(height: 16),
            const Text('User Data', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            // TODO (SECURITY - M6): Full user object rendered as raw string.
            //      Display only what the user needs to see.
            // WHY: Displaying the raw JSON of the user object exposes every field that was stored,
            //      including the auth token and the plaintext password (both of which are in the
            //      userData map in this app). Even if those fields were removed, rendering a raw
            //      object is bad practice — it leaks internal data models and field names to anyone
            //      who glances at the screen or takes a screenshot. Display only the fields the
            //      UI needs: name and email. Nothing else.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.grey[200],
              child: Text('User data: ${jsonEncode(_userData)}'),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                // Camera permission already requested on init (insecure)
              },
              icon: const Icon(Icons.camera_alt),
              label: const Text('Change Profile Photo'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                // TODO (SECURITY - M3): No confirmation dialog, no re-authentication before destructive action.
                //      Require password or biometric confirmation before account deletion.
                // WHY: See _deleteAccount above. The onPressed here goes directly to the delete
                //      function with no warning dialog and no identity check. This is intentionally
                //      placed a second time to show students that the fix belongs in two places:
                //      the UI (a confirmation AlertDialog) and the business logic (_deleteAccount).
                onPressed: _deleteAccount,
                child: const Text('Delete Account', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
