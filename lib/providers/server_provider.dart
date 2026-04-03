import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum ConnectionStatus { idle, testing, connected, failed }

class ServerProvider extends ChangeNotifier {
  static const _urlKey = 'backend_url';
  static const _defaultUrl = 'http://10.0.2.2:5000'; // emulator default

  String _baseUrl = _defaultUrl;
  ConnectionStatus _status = ConnectionStatus.idle;
  String? _errorMessage;

  String get baseUrl => _baseUrl;
  ConnectionStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isConfigured => _baseUrl.isNotEmpty;

  ServerProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_urlKey);
    if (saved != null && saved.isNotEmpty) {
      _baseUrl = saved;
    }
    notifyListeners();
  }

  /// Saves the URL (trims trailing slash) and immediately tests it.
  Future<bool> saveAndTest(String url) async {
    final clean = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.isEmpty) return false;

    _baseUrl = clean;
    _status = ConnectionStatus.testing;
    _errorMessage = null;
    notifyListeners();

    final ok = await _ping(clean);

    if (ok) {
      _status = ConnectionStatus.connected;
      _errorMessage = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_urlKey, clean);
    } else {
      _status = ConnectionStatus.failed;
    }
    notifyListeners();
    return ok;
  }

  /// Pings /api/health or root and considers 200–499 a reachable server.
  Future<bool> _ping(String url) async {
    try {
      final res = await http
          .get(Uri.parse('$url/api/health'))
          .timeout(const Duration(seconds: 6));
      return res.statusCode < 500;
    } catch (_) {
      // Try root as fallback
      try {
        final res = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 6));
        return res.statusCode < 500;
      } catch (e) {
        _errorMessage = e.toString()
            .replaceAll('Exception: ', '')
            .replaceAll('SocketException: ', '');
        return false;
      }
    }
  }

  Future<void> clearUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_urlKey);
    _baseUrl = _defaultUrl;
    _status = ConnectionStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}
