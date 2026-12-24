import 'package:flutter_blueprint/core/storage/session/session_store.dart';
import 'package:material_ui/material_ui.dart';

/// Notifies [GoRouter] when authentication state changes so redirects re-run.
class AuthSessionNotifier extends ChangeNotifier {
  AuthSessionNotifier({required ISessionStore sessionStore})
    : _sessionStore = sessionStore,
      _isAuthenticated = sessionStore.isAuthenticated;

  final ISessionStore _sessionStore;
  bool _isAuthenticated;

  bool get isAuthenticated => _isAuthenticated;

  void markAuthenticated() {
    if (_isAuthenticated) return;
    _isAuthenticated = true;
    notifyListeners();
  }

  Future<void> markUnauthenticated() async {
    await _sessionStore.clear();
    if (!_isAuthenticated) return;
    _isAuthenticated = false;
    notifyListeners();
  }
}
