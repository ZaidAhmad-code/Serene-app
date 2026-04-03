import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/chat_session.dart';
import '../models/assessment.dart';
import '../models/dashboard.dart';

/// All requests carry the session cookie via [_cookie].
/// The cookie is persisted to SharedPreferences so sessions survive app restarts.
/// The base URL is read dynamically from SharedPreferences (set by ServerProvider).
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const _cookieKey = 'session_cookie';
  static const _urlKey = 'backend_url';
  static const _fallbackUrl = 'http://10.0.2.2:5000';

  String? _cookie;
  String? _cachedBaseUrl;

  /// Call once at app startup to restore a saved cookie and URL.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _cookie = prefs.getString(_cookieKey);
    _cachedBaseUrl = prefs.getString(_urlKey);
  }

  /// Always reads the latest saved URL so changes in ServerProvider are
  /// picked up immediately without restarting.
  Future<String> get _baseUrl async {
    if (_cachedBaseUrl != null) return _cachedBaseUrl!;
    final prefs = await SharedPreferences.getInstance();
    _cachedBaseUrl = prefs.getString(_urlKey) ?? _fallbackUrl;
    return _cachedBaseUrl!;
  }

  /// Call after the user saves a new URL so the next request picks it up.
  void invalidateUrl() => _cachedBaseUrl = null;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_cookie != null) 'Cookie': _cookie!,
      };

  Future<void> _storeCookie(Map<String, String> headers) async {
    final sc = headers['set-cookie'];
    if (sc != null && sc.isNotEmpty) {
      _cookie = sc.split(';').first.trim();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cookieKey, _cookie!);
    }
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final base = await _baseUrl;
    final res = await http.get(
        Uri.parse('$base$path'), headers: _headers);
    await _storeCookie(res.headers);
    _check(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final base = await _baseUrl;
    final res = await http.post(
      Uri.parse('$base$path'),
      headers: _headers,
      body: jsonEncode(body),
    );
    await _storeCookie(res.headers);
    _check(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _put(
      String path, Map<String, dynamic> body) async {
    final base = await _baseUrl;
    final res = await http.put(
      Uri.parse('$base$path'),
      headers: _headers,
      body: jsonEncode(body),
    );
    await _storeCookie(res.headers);
    _check(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _delete(String path,
      {Map<String, dynamic>? body}) async {
    final base = await _baseUrl;
    final req = http.Request('DELETE', Uri.parse('$base$path'));
    req.headers.addAll(_headers);
    if (body != null) req.body = jsonEncode(body);
    final client = http.Client();
    try {
      final sr = await client.send(req);
      final res = await http.Response.fromStream(sr);
      await _storeCookie(res.headers);
      _check(res);
      return jsonDecode(res.body) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      Map<String, dynamic> err = {};
      try {
        err = jsonDecode(res.body);
      } catch (_) {}
      throw ApiException(
          err['error'] ?? err['message'] ?? 'HTTP ${res.statusCode}');
    }
  }

  Future<void> clearCookie() async {
    _cookie = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cookieKey);
  }

  // ── AUTH ─────────────────────────────────────────────────────────────────

  Future<AuthResult> login(String username, String password) async {
    final j = await _post(
        '/api/auth/login', {'username': username, 'password': password});
    return AuthResult(
      success: j['success'] == true,
      message: j['message'],
      user: j['user'] != null ? User.fromJson(j['user']) : null,
    );
  }

  Future<AuthResult> register(
      String username, String email, String password) async {
    final j = await _post('/api/auth/register', {
      'username': username,
      'email': email,
      'password': password,
    });
    return AuthResult(
      success: j['success'] == true,
      message: j['message'],
      user: j['user'] != null ? User.fromJson(j['user']) : null,
    );
  }

  Future<void> logout() async {
    await _post('/api/auth/logout', {});
    await clearCookie();
  }

  Future<User?> getProfile() async {
    try {
      final j = await _get('/api/auth/profile');
      return User.fromJson(j['user']);
    } catch (_) {
      return null;
    }
  }

  Future<void> updateProfile(String? displayName, String? bio) async {
    await _put('/api/auth/profile', {
      if (displayName != null) 'display_name': displayName,
      if (bio != null) 'bio': bio,
    });
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    await _post('/api/auth/change-password', {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
  }

  Future<void> deleteAccount(String password) async {
    await _delete('/api/auth/delete-account',
        body: {'password': password});
  }

  // ── CHAT SESSIONS ─────────────────────────────────────────────────────────

  Future<List<ChatSession>> getSessions() async {
    final j = await _get('/api/chats');
    return (j['sessions'] as List? ?? [])
        .map((s) => ChatSession.fromJson(s))
        .toList();
  }

  Future<int> createSession({String title = 'New Chat'}) async {
    final j = await _post('/api/chats', {'title': title});
    return j['id'] as int;
  }

  Future<LoadedSession> loadSession(int sessionId) async {
    final j = await _post('/api/chats/$sessionId/load', {});
    final session = ChatSession.fromJson(j['session']);
    final messages = (j['messages'] as List? ?? [])
        .map((m) => RawMessage(
              message: m['message'] as String? ?? '',
              response: m['response'] as String? ?? '',
              timestamp: m['timestamp'] as String? ?? '',
            ))
        .toList();
    return LoadedSession(session: session, messages: messages);
  }

  Future<void> renameSession(int sessionId, String title) async {
    await _put('/api/chats/$sessionId', {'title': title});
  }

  Future<void> deleteSession(int sessionId) async {
    await _delete('/api/chats/$sessionId');
  }

  Future<void> clearAllChats() async {
    await _delete('/api/chats/clear');
  }

  // ── STREAMING ─────────────────────────────────────────────────────────────
  // POST /api/chat/stream — Server-Sent Events
  // Backend sends:  data: {"type":"token","content":"..."}
  //                 data: {"type":"done","crisis_detected":bool,...}
  //                 data: {"type":"error","message":"..."}

  Future<void> streamMessage({
    required String query,
    required int? sessionId,
    required void Function(String chunk) onToken,
    required void Function(StreamDoneEvent event) onDone,
    void Function(String message)? onError,
  }) async {
    final base = await _baseUrl;
    final client = http.Client();
    try {
      final req = http.Request(
          'POST', Uri.parse('$base/api/chat/stream'));
      req.headers.addAll(_headers);
      req.body =
          jsonEncode({'query': query, 'chat_session_id': sessionId});

      final sr = await client.send(req);
      await _storeCookie(sr.headers);

      if (sr.statusCode < 200 || sr.statusCode >= 300) {
        onError?.call('HTTP ${sr.statusCode}');
        return;
      }

      String buffer = '';
      await for (final chunk in sr.stream.transform(utf8.decoder)) {
        buffer += chunk;
        final lines = buffer.split('\n');
        buffer = lines.removeLast(); // keep incomplete last line

        for (final line in lines) {
          final trimmed = line.trim();
          if (!trimmed.startsWith('data: ')) continue;
          final jsonStr = trimmed.substring(6).trim();
          if (jsonStr.isEmpty) continue;
          try {
            final event =
                jsonDecode(jsonStr) as Map<String, dynamic>;
            final type = event['type'] as String?;
            if (type == 'token') {
              onToken(event['content'] as String? ?? '');
            } else if (type == 'done') {
              onDone(StreamDoneEvent.fromJson(event));
            } else if (type == 'error') {
              onError?.call(
                  event['message'] as String? ?? 'Unknown error');
              return;
            }
          } catch (_) {
            // partial JSON — skip silently
          }
        }
      }
    } finally {
      client.close();
    }
  }

  // ── DASHBOARD ─────────────────────────────────────────────────────────────

  Future<DashboardStats> getDashboardStats() async {
    final j = await _get('/api/dashboard/stats');
    return DashboardStats.fromJson(j);
  }

  Future<void> saveMood(String mood) async {
    await _post('/api/dashboard/mood', {'mood': mood});
  }

  // ── ASSESSMENTS ───────────────────────────────────────────────────────────

  Future<AssessmentGetResponse> getAssessment(String type) async {
    final j = await _get('/api/assessment/$type');
    return AssessmentGetResponse.fromJson(j);
  }

  Future<AssessmentSubmitResponse> submitAssessment(
      String type, List<int> answers) async {
    final j = await _post(
        '/api/assessment/$type', {'answers': answers});
    return AssessmentSubmitResponse.fromJson(j);
  }

  Future<List<AssessmentHistoryItem>> getAssessmentHistory() async {
    final j = await _get('/api/assessment/history');
    return (j['history'] as List? ?? [])
        .map((h) => AssessmentHistoryItem.fromJson(h))
        .toList();
  }

  // ── ANALYTICS ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getSentimentHistory(
      {int limit = 10}) async {
    return await _get(
        '/api/analytics/sentiment-history?limit=$limit');
  }

  Future<Map<String, dynamic>> getMoodTrend({int days = 7}) async {
    return await _get('/api/analytics/mood-trend?days=$days');
  }

  // ── WELLNESS ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getWellnessStats() async {
    return await _get('/api/wellness/stats');
  }
}

// ─── Helper types ─────────────────────────────────────────────────────────────

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class AuthResult {
  final bool success;
  final String? message;
  final User? user;
  AuthResult({required this.success, this.message, this.user});
}

class RawMessage {
  final String message;
  final String response;
  final String timestamp;
  RawMessage(
      {required this.message,
      required this.response,
      required this.timestamp});
}

class LoadedSession {
  final ChatSession session;
  final List<RawMessage> messages;
  LoadedSession({required this.session, required this.messages});
}

class StreamDoneEvent {
  final int? sessionId;
  final bool crisisDetected;
  final String? crisisLevel;
  final String fullResponse;

  StreamDoneEvent({
    this.sessionId,
    required this.crisisDetected,
    this.crisisLevel,
    required this.fullResponse,
  });

  factory StreamDoneEvent.fromJson(Map<String, dynamic> j) =>
      StreamDoneEvent(
        sessionId: j['session_id'] as int?,
        crisisDetected: j['crisis_detected'] == true,
        crisisLevel: j['crisis_level'] as String?,
        fullResponse: j['full_response'] as String? ?? '',
      );
}
