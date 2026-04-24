import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'supabase_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  
  AuthService._internal() {
    _client.auth.onAuthStateChange.listen((data) async {
      if (data.session != null) {
        await _refreshProfile();
      } else {
        _currentProfile = null;
        notifyListeners();
      }
    });
  }

  final SupabaseClient _client = Supabase.instance.client;
  bool _useMock = false;
  Map<String, dynamic>? _currentProfile;
  
  static const String _mockKey = 'cirq_use_mock';
  static const String _onboardedKey = 'cirq_onboarded';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _useMock = prefs.getBool(_mockKey) ?? false;
    
    // Initial sync if already logged in
    if (_client.auth.currentSession != null) {
      await _refreshProfile();
    }
    notifyListeners();
  }

  /// Starts the OTP flow by sending a code to the provided email address.
  Future<void> sendOTP(String email) async {
    try {
      if (email == 'simulator@cirq.com' || email.endsWith('@mock.com')) {
        _useMock = true;
        debugPrint('! SUPABASE: Simulator Email detected. Entering Simulator Mode.');
        debugPrint('👉 Use OTP "000000" to verify.');
        notifyListeners();
        return;
      }

      await _client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
      );
      _useMock = false;
      await _saveMockState(false);
      notifyListeners();
    } catch (e) {
      debugPrint('Supabase Auth Error: $e');
      _useMock = true;
      await _saveMockState(true);
      notifyListeners();
      debugPrint('👉 Fallback to Simulator Mode triggered. Use OTP "000000"');
    }
  }

  /// Verifies the OTP code sent to the email address.
  Future<AuthResponse> verifyOTP({
    required String email,
    required String token,
  }) async {
    if (_useMock && token == '000000') {
      debugPrint('✅ Simulator Mode: Verified with 000000');
      await _saveMockState(true);
      notifyListeners();
      return AuthResponse(session: null, user: null);
    }

    final response = await _client.auth.verifyOTP(
      type: OtpType.magiclink,
      email: email,
      token: token,
    );
    
    if (response.session != null) {
      _useMock = false;
      await _saveMockState(false);
      await _refreshProfile();
    }
    
    return response;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    _useMock = false;
    _currentProfile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_mockKey);
    await prefs.remove(_onboardedKey);
    notifyListeners();
  }

  bool get isMock => _useMock;
  
  // DB-Driven Onboarding Check:
  // User is onboarded only if profile exists and has a college assigned.
  bool get isOnboarded {
    if (_useMock) return false; // Mocks always go through flow for demo
    if (_currentProfile == null) return false;
    return _currentProfile!['college_id'] != null;
  }
  
  Map<String, dynamic>? get profile => _currentProfile;
  
  User? get currentUser => _useMock 
    ? const User(id: 'mock-user-123', aud: '', createdAt: '', appMetadata: {}, userMetadata: {}) 
    : _client.auth.currentUser;
  
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
  
  bool get isAuthenticated => _useMock || _client.auth.currentSession != null;

  Future<void> completeOnboarding() async {
    await _refreshProfile();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardedKey, true);
    notifyListeners();
  }

  Future<void> updateProfile({required String fullName, String? avatarUrl}) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    await SupabaseService().finalizeProfile(
      userId: user.id,
      fullName: fullName,
      collegeId: _currentProfile?['college_id'] ?? '',
      avatarUrl: avatarUrl ?? _currentProfile?['avatar_url'],
    );
    
    await _refreshProfile();
  }

  Future<void> _refreshProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    try {
      final profile = await _client.from('profiles').select().eq('id', user.id).maybeSingle();
      if (profile != null) {
        _currentProfile = profile;
        final prefs = await SharedPreferences.getInstance();
        if (_currentProfile!['college_id'] != null) {
          await prefs.setBool(_onboardedKey, true);
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error refreshing profile: $e');
    }
  }

  Future<void> _saveMockState(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mockKey, value);
  }
}
