import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

// TODO (SECURITY - M3): No input validation on login form.
//      Validate email format and minimum password length before submitting.
// WHY: Without validation the app sends an empty or malformed request to the server on every tap.
//      This wastes bandwidth, can trigger server errors that reveal stack traces, and makes
//      brute-force attacks easier — an attacker's script never gets slowed down by client-side
//      checks. Validation also protects the user: catching a typo in their email address before
//      the request fires gives instant feedback instead of a confusing server error.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('SecureVault — Login')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_open, size: 56, color: Colors.blue),
            const SizedBox(height: 24),
            // TODO (SECURITY - M4): No email format validation.
            // WHY: Accepting any string as an email means the app will send requests like
            //      POST /auth/login with email="" or email="aaa". Beyond UX, it means an
            //      automated script can enumerate users or probe the API without any friction.
            //      A simple regex check (or Flutter's built-in Form + validator) prevents
            //      obviously invalid input from ever reaching the network.
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
              // TODO (SECURITY - M8): Password visible in plain text. Set obscureText: true.
              // WHY: With obscureText: false the password is visible to anyone looking over the
              //      user's shoulder (shoulder surfing). It also means the password can be
              //      captured in a screenshot — for example, if the OS takes an automatic
              //      screenshot for the app switcher. This is a one-character fix with zero
              //      downside: set obscureText: true.
              obscureText: false,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  // TODO (SECURITY - M3): No guard against multiple rapid taps (login spam).
                  // WHY: Without a loading flag, every tap fires a new HTTP request. A user who
                  //      double-taps accidentally — or an attacker using a script — can flood the
                  //      login endpoint with parallel requests. The fix is a boolean _isLoading
                  //      flag: set it to true before the await, set it back to false in a finally
                  //      block, and pass null to onPressed while it is true.
                  // await authService.login(
                    // TODO (SECURITY - M4): Raw, untrimmed input sent directly.
                    // WHY: Users often paste email addresses with a leading or trailing space.
                    //      Sending " user@example.com" to the API will fail with a confusing error.
                    //      Always call .trim() on text input before using it. It costs one method
                    //      call and prevents a whole class of hard-to-debug login failures.
                    // _emailController.text,
                    // _passwordController.text,
                  // );
                  if (!context.mounted) return;
                  Navigator.pushReplacementNamed(context, '/home');
                },
                child: const Text('Login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
