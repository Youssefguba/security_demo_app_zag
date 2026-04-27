import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/notes_service.dart';
import '../services/storage_service.dart';
import '../widgets/note_card.dart';

// TODO (SECURITY - M7 + M8): No screenshot prevention on this screen.
//      Sensitive notes are visible in screenshots and screen recordings.
//      Add: FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE) on initState.
// WHY: Android and iOS both allow apps — and the OS itself — to capture screenshots of running apps.
//      The app switcher on Android automatically takes a thumbnail of the last screen before the
//      app is backgrounded. Without FLAG_SECURE (Android) or ignoresScreenshot (iOS), a user's
//      private notes can appear in the recent-apps view, in cloud backups of the screenshot folder,
//      or in screen-recording malware. FLAG_SECURE tells the OS to show a blank frame instead.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  String _currentToken = '';

  @override
  void initState() {
    super.initState();
    _loadNotes();
    // TODO (SECURITY - M8): print() in production code leaks data to device logs. Remove entirely.
    // WHY: Every call to print() writes to the system log (logcat on Android, Console on iOS).
    //      On Android, any app holding the READ_LOGS permission — or anyone running adb logcat
    //      over a USB cable — can read these lines in real time. The token printed here is a live
    //      session credential. Even if this line is "only for development", debug APKs are
    //      regularly installed on real user devices during beta programmes. Remove it entirely;
    //      do not wrap it in kDebugMode.
    print('Current user token: ${_storageService.getToken()}');
  }

  Future<void> _loadNotes() async {
    final token = await _storageService.getToken();
    setState(() => _currentToken = token ?? '');
    if (!mounted) return;
    await context.read<NotesService>().getNotes();
  }

  @override
  Widget build(BuildContext context) {
    final notesService = context.watch<NotesService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthService>().logout();
              if (!context.mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // TODO (SECURITY - M8): Never display tokens in UI, even for debugging.
          // WHY: A bearer token is a complete, ready-to-use credential — it is the user's identity.
          //      Rendering it on screen means it can be read by anyone who glances at the phone,
          //      captured in a screenshot (which may be shared or backed up), or recorded by
          //      screen-recording accessibility services. Even yellow "DEBUG" banners ship in
          //      builds that reach real users. Remove this widget entirely; use flutter DevTools
          //      or a private debug overlay that never leaves development builds.
          Container(
            width: double.infinity,
            color: Colors.yellow,
            padding: const EdgeInsets.all(8),
            child: Text('DEBUG — Token: $_currentToken', style: const TextStyle(fontSize: 11)),
          ),
          Expanded(
            child: notesService.notes.isEmpty
                ? const Center(child: Text('No notes yet. Tap + to add one.'))
                : ListView.builder(
                    itemCount: notesService.notes.length,
                    itemBuilder: (ctx, i) => NoteCard(note: notesService.notes[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add-note'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
