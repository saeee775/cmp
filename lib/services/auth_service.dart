import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  
  AuthService._internal() {
    _client.auth.onAuthStateChange.listen((data) {
      notifyListeners();
    });
  }

  final SupabaseClient _client = Supabase.instance.client;
  bool _useMock = false;
  static const String _mockKey = 'cirq_use_mock';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _useMock = prefs.getBool(_mockKey) ?? false;
    notifyListeners();
  }

  /// Starts the OTP flow by sending an SMS to the provided phone number.
  Future<void> sendOTP(String phoneNumber) async {
    try {
      await _client.auth.signInWithOtp(
        phone: phoneNumber,
      );
      _useMock = false;
      await _saveMockState(false);
      notifyListeners();
    } catch (e) {
      if (e.toString().contains('phone_provider_disabled')) {
        debugPrint('⚠️ SUPABASE: Phone provider is disabled. Entering Simulator Mode.');
        debugPrint('👉 Use OTP "000000" to verify.');
        _useMock = true;
        // Don't save yet, wait for verification
        notifyListeners();
        return; 
      }
      rethrow;
    }
  }

  /// Verifies the OTP code sent to the phone number.
  Future<AuthResponse> verifyOTP({
    required String phoneNumber,
    required String token,
  }) async {
    if (_useMock && token == '000000') {
      debugPrint('✅ Simulator Mode: Verified with 000000');
      await _saveMockState(true);
      notifyListeners();
      return AuthResponse(session: null, user: null);
    }

    final response = await _client.auth.verifyOTP(
      type: OtpType.sms,
      phone: phoneNumber,
      token: token,
    );
    
    if (response.session != null) {
      _useMock = false;
      await _saveMockState(false);
      notifyListeners();
    }
    
    return response;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    _useMock = false;
    await _saveMockState(false);
    notifyListeners();
  }

  bool get isMock => _useMock;
  
  User? get currentUser => _useMock 
    ? const User(id: 'mock-user-123', aud: '', createdAt: '', appMetadata: {}, userMetadata: {}) 
    : _client.auth.currentUser;
  
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
  
  bool get isAuthenticated => _useMock || _client.auth.currentSession != null;

  Future<void> _saveMockState(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mockKey, value);
  }
}
