import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../models/chat_session.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final _api = ApiService();

  List<ChatMessage> _messages = [];
  List<ChatSession> _sessions = [];
  int? _currentSessionId;
  bool _isStreaming = false;
  bool _crisisDetected = false;

  List<ChatMessage> get messages => _messages;
  List<ChatSession> get sessions => _sessions;
  int? get currentSessionId => _currentSessionId;
  bool get isStreaming => _isStreaming;
  bool get crisisDetected => _crisisDetected;

  Future<void> loadSessions() async {
    try {
      _sessions = await _api.getSessions();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadSession(int sessionId) async {
    try {
      final data = await _api.loadSession(sessionId);
      _currentSessionId = sessionId;
      _messages = [];
      for (var i = 0; i < data.messages.length; i++) {
        final m = data.messages[i];
        _messages.add(ChatMessage(
          id: 'user-$i',
          role: MessageRole.user,
          content: m.message,
          timestamp: DateTime.tryParse(m.timestamp) ?? DateTime.now(),
        ));
        _messages.add(ChatMessage(
          id: 'bot-$i',
          role: MessageRole.bot,
          content: m.response,
          timestamp: DateTime.tryParse(m.timestamp) ?? DateTime.now(),
        ));
      }
      notifyListeners();
    } catch (_) {}
  }

  void startNewChat() {
    _messages = [];
    _currentSessionId = null;
    _crisisDetected = false;
    notifyListeners();
  }

  Future<void> deleteSession(int sessionId) async {
    await _api.deleteSession(sessionId);
    if (_currentSessionId == sessionId) startNewChat();
    await loadSessions();
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty || _isStreaming) return;

    final userMsg = ChatMessage(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      role: MessageRole.user,
      content: content,
      timestamp: DateTime.now(),
    );

    final botMsgId = 'bot-${DateTime.now().millisecondsSinceEpoch}';
    final botMsg = ChatMessage(
      id: botMsgId,
      role: MessageRole.bot,
      content: '',
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    _messages = [..._messages, userMsg, botMsg];
    _isStreaming = true;
    notifyListeners();

    try {
      await _api.streamMessage(
        query: content,
        sessionId: _currentSessionId,
        onToken: (chunk) {
          final idx = _messages.indexWhere((m) => m.id == botMsgId);
          if (idx != -1) {
            _messages[idx].content += chunk;
            notifyListeners();
          }
        },
        onDone: (event) {
          final idx = _messages.indexWhere((m) => m.id == botMsgId);
          if (idx != -1) {
            _messages[idx].isStreaming = false;
            _messages[idx].isCrisis = event.crisisDetected;
          }
          if (event.sessionId != null) {
            _currentSessionId = event.sessionId;
          }
          _isStreaming = false;
          _crisisDetected = event.crisisDetected;
          notifyListeners();
          Future.delayed(const Duration(milliseconds: 300), loadSessions);
        },
        onError: (msg) {
          final idx = _messages.indexWhere((m) => m.id == botMsgId);
          if (idx != -1) {
            _messages[idx].content = 'Sorry, something went wrong: $msg';
            _messages[idx].isStreaming = false;
          }
          _isStreaming = false;
          notifyListeners();
        },
      );
    } catch (e) {
      final idx = _messages.indexWhere((m) => m.id == botMsgId);
      if (idx != -1) {
        _messages[idx].content = 'Sorry, something went wrong. Please try again.';
        _messages[idx].isStreaming = false;
      }
      _isStreaming = false;
      notifyListeners();
    }
  }
}
