import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../core/palette.dart';
import '../widgets/glow_circle.dart';
import '../services/auth_service.dart';
import '../services/supabase_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final AuthService _auth = AuthService();
  final SupabaseService _db = SupabaseService();
  
  String _phone = '';
  String _selectedLocation = 'Maharashtra';
  String _selectedCollegeId = 'iiitn';
  XFile? _idCardPhoto;
  bool _isLoading = false;

  void _next() => _pageController.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOutQuart);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          // Global Background Glows
          const GlowCircle(top: -150, right: -100, color: Color(0x44E8703A), size: 400),
          const GlowCircle(bottom: -200, left: -150, color: Color(0x33E8703A), size: 500),
          
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _WelcomeStep(onNext: _next),
              _PhoneStep(
                onNext: (phone) async {
                  setState(() { _phone = phone; _isLoading = true; });
                  try {
                    await _auth.sendOTP(phone);
                    _next();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  } finally {
                    setState(() => _isLoading = false);
                  }
                },
                isLoading: _isLoading,
              ),
              _OTPStep(
                phone: _phone,
                onNext: (code) async {
                  setState(() => _isLoading = true);
                  try {
                    await _auth.verifyOTP(phoneNumber: _phone, token: code);
                    _next();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verification Failed: $e')));
                  } finally {
                    setState(() => _isLoading = false);
                  }
                },
                isLoading: _isLoading,
              ),
              _SelectionStep(
                label: 'Where is your college located?',
                options: ['Maharashtra', 'Delhi', 'Karnataka'],
                onNext: (val) {
                  setState(() => _selectedLocation = val);
                  _next();
                },
              ),
              _SelectionStep(
                label: 'What is the name of your college?',
                options: ['IIIT Nagpur', 'YCCE Nagpur'],
                onNext: (val) {
                  setState(() => _selectedCollegeId = val == 'IIIT Nagpur' ? 'iiitn' : 'ycce');
                  _next();
                },
              ),
              _IDUploadStep(
                onComplete: (photo) async {
                  setState(() { _idCardPhoto = photo; _isLoading = true; });
                  try {
                    String idUrl = 'https://placeholder.com/id.jpg';
                    
                    final user = _auth.currentUser;
                    
                    // 1. Only perform real upload & DB write if we have a real Supabase session
                    if (user != null && !_auth.isMock) {
                      idUrl = await _db.uploadVerificationId(photo);
                      await _db.finalizeProfile(
                        userId: user.id,
                        collegeId: _selectedCollegeId,
                        idImageUrl: idUrl,
                      );
                    } else {
                      debugPrint('🛠️ Simulator: Skipping real storage upload and database write.');
                    }
                    
                    context.go('/');
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Finalization Error: $e')));
                  } finally {
                    setState(() => _isLoading = false);
                  }
                },
                isLoading: _isLoading,
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black45,
              child: const Center(child: CircularProgressIndicator(color: kOrange)),
            ),
        ],
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  final VoidCallback onNext;
  const _WelcomeStep({required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(flex: 3),
            const Text(
              "your college\nlife, beyond\nlectures.",
              style: TextStyle(
                fontSize: 64, 
                fontWeight: FontWeight.w900, 
                color: kText, 
                height: 0.9, 
                letterSpacing: -3,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Campus-only marketplace for students. \nBuy, sell, and connect safely.",
              style: TextStyle(color: kSub, fontSize: 16, height: 1.5),
            ),
            const Spacer(flex: 2),
            ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                minimumSize: const Size(double.infinity, 70),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 0,
              ),
              child: const Text('Get Started', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 24),
            Center(
              child: GestureDetector(
                onTap: () => onNext(),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(color: kSub, fontSize: 14),
                      children: [
                        TextSpan(text: 'Already verified? '),
                        TextSpan(
                          text: 'Login', 
                          style: TextStyle(color: kWhite, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneStep extends StatelessWidget {
  final Function(String) onNext;
  final bool isLoading;
  _PhoneStep({required this.onNext, required this.isLoading});

  final _phoneC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            IconButton(
              icon: const Icon(Icons.arrow_back, color: kSub),
              onPressed: () => Navigator.maybePop(context),
            ),
            const SizedBox(height: 20),
            const Text('Verify your account', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kText, letterSpacing: -1)),
            const SizedBox(height: 12),
            const Text('Enter your WhatsApp number\nto receive a verification code.', style: TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 48),
            TextField(
              controller: _phoneC,
              keyboardType: TextInputType.phone,
              autofocus: true,
              style: const TextStyle(fontSize: 24, color: kWhite, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: '+91 ',
                prefixStyle: const TextStyle(color: kOrange, fontWeight: FontWeight.bold, fontSize: 24),
                hintText: '00000 00000',
                hintStyle: TextStyle(color: kSub.withOpacity(0.2)),
                filled: true,
                fillColor: kSurface,
                contentPadding: const EdgeInsets.all(24),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: kOrange, width: 2)),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                 if (_phoneC.text.length >= 10) onNext('+91${_phoneC.text}');
                 else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid 10-digit number')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                minimumSize: const Size(double.infinity, 70),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text("Continue", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _OTPStep extends StatelessWidget {
  final String phone;
  final Function(String) onNext;
  final bool isLoading;
  const _OTPStep({required this.phone, required this.onNext, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text('Enter Code', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kText, letterSpacing: -1)),
            const SizedBox(height: 12),
            Text('We sent a 6-digit code to $phone', style: const TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 60),
            TextField(
              maxLength: 6,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              autofocus: true,
              style: const TextStyle(fontSize: 48, letterSpacing: 12, color: kOrange, fontWeight: FontWeight.w900),
              decoration: InputDecoration(
                counterText: '',
                hintText: '000000',
                hintStyle: TextStyle(color: kSub.withOpacity(0.1)),
                border: InputBorder.none,
              ),
              onChanged: (v) {
                if (v.length == 6) onNext(v);
              },
            ),
            const Spacer(),
            Center(child: TextButton(onPressed: () {}, child: const Text("Didn't receive code? Resend", style: TextStyle(color: kOrangeL)))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SelectionStep extends StatelessWidget {
  final String label;
  final List<String> options;
  final Function(String) onNext;
  const _SelectionStep({required this.label, required this.options, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            Text(label, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kWhite, height: 1.1, letterSpacing: -1)),
            const SizedBox(height: 48),
            ...options.map((opt) => Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                onTap: () => onNext(opt),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                title: Text(opt, style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold, fontSize: 18)),
                trailing: const Icon(Icons.arrow_forward_ios, color: kOrange, size: 16),
                tileColor: kSurface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: kBorder.withOpacity(0.3))),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _IDUploadStep extends StatelessWidget {
  final Function(XFile) onComplete;
  final bool isLoading;
  const _IDUploadStep({required this.onComplete, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            const Text('Final Step', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kWhite, letterSpacing: -1)),
            const SizedBox(height: 12),
            const Text('Snap a photo of your College ID to verify your campus access.', style: TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 60),
            GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final photo = await picker.pickImage(source: ImageSource.camera);
                if (photo != null) onComplete(photo);
              },
              child: Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: kOrange.withOpacity(0.3), width: 2, style: BorderStyle.none),
                ).copyWith(
                  border: Border.all(color: kOrange.withOpacity(0.2), width: 1.5)
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt_rounded, color: kOrange, size: 64),
                    SizedBox(height: 16),
                    Text('Capture ID Card', style: TextStyle(color: kOrange, fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const Spacer(),
            const Center(child: Text('You will get instant access while we verify details.', textAlign: TextAlign.center, style: TextStyle(color: kSub, fontSize: 13))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
