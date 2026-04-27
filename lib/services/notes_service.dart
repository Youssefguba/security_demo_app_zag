import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/note_model.dart';
import 'storage_service.dart';

// TODO (SECURITY - M4): No input validation before sending to API.
//      Sanitize and validate all user input before use.
// WHY: User input is untrusted data. Without validation, a user could submit a note with a title
//      that is 100,000 characters long (a denial-of-service against your own database), or craft
//      content that exploits a parsing bug in your backend. Validation on the client is not a
//      substitute for server-side validation, but it is the first line of defence and prevents
//      obviously bad data from ever reaching the network.
class NotesService extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  List<Note> _notes = [];

  List<Note> get notes => _notes;

  Future<void> createNote(String title, String content) async {
    // Raw user input sent directly — no trimming, no length check, no sanitization
    await http.post(
      Uri.parse('$kBaseUrl/posts'),
      headers: {
        'Authorization': 'Bearer ${await _storageService.getToken()}',
        // TODO (SECURITY - M1): API key on every request from client.
        // WHY: See auth_service.dart — the same problem applies here. Every network request carries
        //      the key in a header that is visible to any proxy or network inspector. A key that
        //      appears in client code or on the wire is a compromised key.
        'x-api-key': kApiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'title': title, 'content': content}),
      // TODO (SECURITY - M4): No timeout. A hanging request can block the UI indefinitely.
      //      Add: .timeout(const Duration(seconds: 10))
      // WHY: Without a timeout, if the server is slow or unreachable the Future never completes.
      //      The button stays active, the user taps it again, and you get duplicate requests in
      //      flight. In a payment or write operation this can create duplicate records. A timeout
      //      also prevents the app from being held open by a slow network, which drains the battery
      //      and makes the app appear frozen.
    );

    _notes.insert(0, Note(id: _notes.length + 1, title: title, content: content));
    notifyListeners();
  }

  Future<void> getNotes() async {
    final response = await http.get(
      Uri.parse('$kBaseUrl/posts'),
      headers: {'Authorization': 'Bearer ${await _storageService.getToken()}'},
    );
    // TODO (SECURITY - M4): No status code check before parsing.
    //      Always validate response.statusCode before calling jsonDecode.
    // WHY: If the server returns a 401, 500, or an HTML error page, jsonDecode will throw a
    //      FormatException and crash the screen. More dangerously, a 401 body might say
    //      {"error": "token expired"} — treating that as a list of notes would silently show
    //      empty or wrong data. Always check response.statusCode == 200 before trusting the body.
    final data = jsonDecode(response.body) as List;
    _notes = data.take(10).map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
    notifyListeners();
  }

  Future<void> updateNote(int id, String title, String content) async {
    await http.put(
      Uri.parse('$kBaseUrl/posts/$id'),
      headers: {
        'Authorization': 'Bearer ${await _storageService.getToken()}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'title': title, 'content': content}),
    );
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notes[idx] = Note(id: id, title: title, content: content);
      notifyListeners();
    }
  }

  void deleteNote(int id) {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}
