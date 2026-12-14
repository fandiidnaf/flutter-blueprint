/// Session credential & active tenant context store used by network and routing layers.
abstract interface class ISessionStore {
  String? get accessToken;
  String? get userId;
  String? get tenantId;
  String? get deviceSession;
  bool get isAuthenticated;

  Future<void> saveSession({
    required String accessToken,
    String? userId,
    String? tenantId,
    String? deviceSession,
  });

  Future<void> clear();
}

/// Baseline in-memory session store; swap with secure storage when implementing auth persistence.
class InMemorySessionStore implements ISessionStore {
  String? _accessToken;
  String? _userId;
  String? _tenantId;
  String? _deviceSession;

  @override
  String? get accessToken => _accessToken;

  @override
  String? get userId => _userId;

  @override
  String? get tenantId => _tenantId;

  @override
  String? get deviceSession => _deviceSession;

  @override
  bool get isAuthenticated => _accessToken != null && _accessToken!.isNotEmpty;

  @override
  Future<void> saveSession({
    required String accessToken,
    String? userId,
    String? tenantId,
    String? deviceSession,
  }) async {
    _accessToken = accessToken;
    _userId = userId;
    _tenantId = tenantId;
    _deviceSession = deviceSession;
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    _userId = null;
    _tenantId = null;
    _deviceSession = null;
  }
}
