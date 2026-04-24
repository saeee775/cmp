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
  
  String _email = '';
  String _fullName = '';
  XFile? _avatar;
  String _selectedLocation = '';
  String _selectedCollegeId = '';
  XFile? _idCardPhoto;
  List<String> _selectedInterests = [];
  bool _isLoading = false;

  List<String> _locations = [];
  List<Map<String, dynamic>> _colleges = [];

  @override
  void initState() {
    super.initState();
    _loadLocations();
    
    // Smart Resume: If already authenticated, skip the Welcome/Email/OTP steps.
    if (_auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pageController.jumpToPage(4); // Jump to Name Step
      });
    }
  }

  Future<void> _loadLocations() async {
    try {
      final locs = await _db.fetchLocations();
      setState(() => _locations = locs.isEmpty ? ['Maharashtra', 'Delhi', 'Karnataka'] : locs);
    } catch (_) {
      setState(() => _locations = ['Maharashtra', 'Delhi', 'Karnataka']);
    }
  }

  Future<void> _loadColleges(String city) async {
    setState(() => _isLoading = true);
    try {
      final colls = await _db.fetchCollegesByCity(city);
      setState(() => _colleges = colls);
    } catch (_) {
      setState(() => _colleges = []);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _next() => _pageController.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOutQuart);
  void _prev() => _pageController.previousPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOutQuart);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          const GlowCircle(top: -150, right: -100, color: Color(0x44E8703A), size: 400),
          const GlowCircle(bottom: -200, left: -150, color: Color(0x33E8703A), size: 500),
          
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _WelcomeStep(onNext: _next),
              _CommitmentStep(onNext: _next, onBack: _prev),
              _EmailStep(
                onNext: (email) async {
                  setState(() { _email = email; _isLoading = true; });
                  try {
                    await _auth.sendOTP(email);
                    _next();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  } finally {
                    setState(() => _isLoading = false);
                  }
                },
                onBack: _prev,
                isLoading: _isLoading,
              ),
              _OTPStep(
                identifier: _email,
                onNext: (code) async {
                  if (_isLoading) return; 
                  setState(() => _isLoading = true);
                  try {
                    await _auth.verifyOTP(email: _email, token: code);
                    _next();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verification Failed: $e')));
                  } finally {
                    setState(() => _isLoading = false);
                  }
                },
                onResend: () async {
                  setState(() => _isLoading = true);
                  try {
                    await _auth.sendOTP(_email);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification code resent!')));
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                  } finally {
                    setState(() => _isLoading = false);
                  }
                },
                onBack: _prev,
                isLoading: _isLoading,
              ),
              _NameStep(
                onNext: (name) {
                  setState(() => _fullName = name);
                  _next();
                },
                onBack: _prev,
              ),
              _AvatarStep(
                onNext: (photo) {
                  setState(() => _avatar = photo);
                  _next();
                },
                onBack: _prev,
              ),
              _SelectionStep(
                label: 'Where is your college located?',
                options: _locations,
                onNext: (val) async {
                  setState(() => _selectedLocation = val);
                  await _loadColleges(val);
                  _next();
                },
                onBack: _prev,
              ),
              _SelectionStep(
                label: 'What is the name of your college?',
                options: [..._colleges.map((e) => e['name'] as String), 'My college is not listed'],
                onNext: (val) {
                  if (val == 'My college is not listed') {
                    setState(() => _selectedCollegeId = 'request_campus');
                  } else {
                    final college = _colleges.firstWhere((e) => e['name'] == val);
                    setState(() => _selectedCollegeId = college['id']);
                  }
                  _next();
                },
                onBack: _prev,
              ),
              _IDUploadStep(
                onComplete: (photo) {
                  setState(() => _idCardPhoto = photo);
                  _next();
                },
                onBack: _prev,
              ),
              _InterestsStep(
                onNext: (interests) {
                  setState(() => _selectedInterests = interests);
                  _next();
                },
                onBack: _prev,
              ),
              _SafetyStep(
                onComplete: () async {
                  setState(() => _isLoading = true);
                  try {
                    final user = _auth.currentUser;
                    if (user != null && !_auth.isMock) {
                      String? avatarUrl;
                      
                      // 1. Upload Avatar
                      if (_avatar != null && _avatar!.path.isNotEmpty) {
                        try {
                          avatarUrl = await _db.uploadAvatar(_avatar!);
                        } catch (e) {
                          debugPrint('Avatar upload failed: $e');
                        }
                      }

                      // 2. Upload ID Photo (internal verification)
                      if (_idCardPhoto != null) {
                        try {
                          await _db.uploadVerificationId(_idCardPhoto!);
                        } catch (e) {
                          debugPrint('ID upload failed: $e');
                        }
                      }

                      // 3. Finalize DB Profile
                      await _db.finalizeProfile(
                        userId: user.id,
                        fullName: _fullName,
                        collegeId: _selectedCollegeId,
                        avatarUrl: avatarUrl,
                      );
                    }
                    
                    // 4. Mark local state as complete
                    await _auth.completeOnboarding();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Finalization Error: $e')));
                  } finally {
                    setState(() => _isLoading = false);
                  }
                },
                onBack: _prev,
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
              "the inner cirq\nof your\ncampus.",
              style: TextStyle(
                fontSize: 64, 
                fontWeight: FontWeight.w900, 
                color: kText, 
                height: 0.85, 
                letterSpacing: -4,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Exclusive access for verified students. \nBuy, sell, and build trust in your cirq.",
              style: TextStyle(color: kSub, fontSize: 16, height: 1.5, letterSpacing: -0.2),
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

class _EmailStep extends StatelessWidget {
  final Function(String) onNext;
  final VoidCallback onBack;
  final bool isLoading;
  _EmailStep({required this.onNext, required this.onBack, required this.isLoading});

  final _emailC = TextEditingController();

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
              onPressed: onBack,
            ),
            const SizedBox(height: 20),
            const Text('Verify your email', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kText, letterSpacing: -1)),
            const SizedBox(height: 12),
            const Text('Enter your college email\nto receive a verification code.', style: TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 48),
            TextField(
              controller: _emailC,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              style: const TextStyle(fontSize: 20, color: kWhite, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'student@college.edu',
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
                 if (_emailC.text.contains('@') && _emailC.text.contains('.')) onNext(_emailC.text.trim());
                 else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid email address')));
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
  final String identifier;
  final Function(String) onNext;
  final VoidCallback onResend;
  final VoidCallback onBack;
  final bool isLoading;
  _OTPStep({required this.identifier, required this.onNext, required this.onResend, required this.onBack, required this.isLoading});

  final _otpC = TextEditingController();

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
              onPressed: onBack,
            ),
            const SizedBox(height: 20),
            const Text('Enter Code', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kText, letterSpacing: -1)),
            const SizedBox(height: 12),
            Text('We sent a verification code to $identifier', style: const TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 60),
            TextField(
              controller: _otpC,
              maxLength: 8,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              autofocus: true,
              style: const TextStyle(fontSize: 40, letterSpacing: 8, color: kOrange, fontWeight: FontWeight.w900),
              decoration: InputDecoration(
                counterText: '',
                hintText: '00000000',
                hintStyle: TextStyle(color: kSub.withOpacity(0.1)),
                border: InputBorder.none,
              ),
              onChanged: (v) {
                if (v.length == 8) onNext(v);
              },
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () => onNext(_otpC.text),
                child: const Text('Verify Manually', style: TextStyle(color: kOrange, fontWeight: FontWeight.bold)),
              ),
            ),
            const Spacer(),
            Center(child: TextButton(onPressed: onResend, child: const Text("Didn't receive code? Resend", style: TextStyle(color: kOrangeL)))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _NameStep extends StatelessWidget {
  final Function(String) onNext;
  final VoidCallback onBack;
  _NameStep({required this.onNext, required this.onBack});

  final _nameC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: kSub),
              onPressed: onBack,
            ),
            const SizedBox(height: 20),
            const Text("What should we\ncall you?", style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: kText, height: 1.0, letterSpacing: -2)),
            const SizedBox(height: 12),
            const Text('Your full name helps students trust you.', style: TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 48),
            TextField(
              controller: _nameC,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 24, color: kWhite, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'Full Name',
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
                 if (_nameC.text.split(' ').length >= 2) onNext(_nameC.text);
                 else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your full name (First & Last)')));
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

class _SelectionStep extends StatelessWidget {
  final String label;
  final List<String> options;
  final Function(String) onNext;
  final VoidCallback? onBack;
  const _SelectionStep({required this.label, required this.options, required this.onNext, this.onBack});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            if (onBack != null)
              IconButton(
                icon: const Icon(Icons.arrow_back, color: kSub),
                onPressed: onBack,
              ),
            const SizedBox(height: 20),
            Text(label, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kWhite, height: 1.1, letterSpacing: -1)),
            const SizedBox(height: 48),
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                   final opt = options[index];
                   return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      onTap: () => onNext(opt),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      title: Text(opt, style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold, fontSize: 18)),
                      trailing: const Icon(Icons.arrow_forward_ios, color: kOrange, size: 16),
                      tileColor: kSurface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: kBorder.withOpacity(0.3))),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommitmentStep extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  const _CommitmentStep({required this.onNext, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(icon: const Icon(Icons.arrow_back, color: kSub), onPressed: onBack),
            const SizedBox(height: 40),
            const Text("Our Trust\nPact.", style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: kText, height: 1.0, letterSpacing: -2)),
            const SizedBox(height: 24),
            const Text("By joining Cirq, you agree to:", style: TextStyle(color: kSub, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            _buildRule(Icons.verified_user_rounded, "Be a real student", "No fake IDs, no outside intruders."),
            _buildRule(Icons.handshake_rounded, "Trade Fairly", "Honest descriptions, fair prices."),
            _buildRule(Icons.security_rounded, "Stay Safe", "Meet in public campus areas only."),
            const Spacer(),
            ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                minimumSize: const Size(double.infinity, 70),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text("I Agree", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRule(IconData icon, String title, String sub) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Icon(icon, color: kOrange, size: 28),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(sub, style: const TextStyle(color: kSub, fontSize: 13)),
          ])),
        ],
      ),
    );
  }
}

class _AvatarStep extends StatefulWidget {
  final Function(XFile) onNext;
  final VoidCallback onBack;
  const _AvatarStep({required this.onNext, required this.onBack});

  @override
  State<_AvatarStep> createState() => _AvatarStepState();
}

class _AvatarStepState extends State<_AvatarStep> {
  XFile? _image;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(icon: const Icon(Icons.arrow_back, color: kSub), onPressed: widget.onBack),
            const SizedBox(height: 20),
            const Text("Show your\nface.", style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: kText, height: 1.0, letterSpacing: -2)),
            const SizedBox(height: 12),
            const Text('A profile picture increases your sales by 40%.', style: TextStyle(color: kSub, fontSize: 16)),
            const Spacer(),
            Center(
              child: GestureDetector(
                onTap: () async {
                  final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                  if (img != null) setState(() => _image = img);
                },
                child: Container(
                  width: 200, height: 200,
                  decoration: BoxDecoration(color: kSurface, shape: BoxShape.circle, border: Border.all(color: kOrange.withOpacity(0.3), width: 2)),
                  child: _image == null 
                    ? const Icon(Icons.add_a_photo_rounded, color: kOrange, size: 48)
                    : ClipRRect(borderRadius: BorderRadius.circular(100), child: Image.network(_image!.path, fit: BoxFit.cover)),
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                if (_image != null) widget.onNext(_image!);
                else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a photo')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                minimumSize: const Size(double.infinity, 70),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text("Continue", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 12),
            Center(child: TextButton(onPressed: () => widget.onNext(XFile('')), child: const Text('Skip for now', style: TextStyle(color: kSub)))),
          ],
        ),
      ),
    );
  }
}

class _IDUploadStep extends StatelessWidget {
  final Function(XFile) onComplete;
  final VoidCallback onBack;
  const _IDUploadStep({required this.onComplete, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(icon: const Icon(Icons.arrow_back, color: kSub), onPressed: onBack),
            const SizedBox(height: 20),
            const Text('Verify Campus.', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: kWhite, height: 1.0, letterSpacing: -2)),
            const SizedBox(height: 12),
            const Text('Snap a photo of your College ID to get instant access.', style: TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 60),
            GestureDetector(
              onTap: () async {
                final photo = await ImagePicker().pickImage(source: ImageSource.camera);
                if (photo != null) onComplete(photo);
              },
              child: Container(
                height: 240, width: double.infinity,
                decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(32), border: Border.all(color: kOrange.withOpacity(0.2), width: 1.5)),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.camera_alt_rounded, color: kOrange, size: 64),
                  SizedBox(height: 16),
                  Text('Capture ID Card', style: TextStyle(color: kOrange, fontSize: 18, fontWeight: FontWeight.w800)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InterestsStep extends StatefulWidget {
  final Function(List<String>) onNext;
  final VoidCallback onBack;
  const _InterestsStep({required this.onNext, required this.onBack});

  @override
  State<_InterestsStep> createState() => _InterestsStepState();
}

class _InterestsStepState extends State<_InterestsStep> {
  final List<String> _options = ['Books', 'Tech', 'Furniture', 'Cycles', 'Dorm Decor', 'Clothing', 'Notes'];
  final List<String> _selected = [];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(icon: const Icon(Icons.arrow_back, color: kSub), onPressed: widget.onBack),
            const SizedBox(height: 20),
            const Text("Personalize\nFeed.", style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: kText, height: 1.0, letterSpacing: -2)),
            const SizedBox(height: 12),
            const Text('What are you looking for?', style: TextStyle(color: kSub, fontSize: 16)),
            const SizedBox(height: 40),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: _options.map((opt) {
                final active = _selected.contains(opt);
                return GestureDetector(
                  onTap: () => setState(() => active ? _selected.remove(opt) : _selected.add(opt)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(color: active ? kOrange : kSurface, borderRadius: BorderRadius.circular(100), border: Border.all(color: active ? kOrange : kBorder)),
                    child: Text(opt, style: TextStyle(color: active ? kWhite : kSub, fontWeight: FontWeight.bold)),
                  ),
                );
              }).toList(),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => widget.onNext(_selected),
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                minimumSize: const Size(double.infinity, 70),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text("Continue", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyStep extends StatelessWidget {
  final VoidCallback onComplete;
  final VoidCallback onBack;
  final bool isLoading;
  const _SafetyStep({required this.onComplete, required this.onBack, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(icon: const Icon(Icons.arrow_back, color: kSub), onPressed: onBack),
            const SizedBox(height: 20),
            const Text("Stay\nSafe.", style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: kText, height: 1.0, letterSpacing: -2)),
            const SizedBox(height: 32),
            _buildSafetyItem(Icons.group_rounded, "Always meet in daylight & public spots."),
            _buildSafetyItem(Icons.qr_code_rounded, "Use UPI or cash. Never pay in advance."),
            _buildSafetyItem(Icons.person_pin_circle_rounded, "Preferred: Campus Gate or Library."),
            const Spacer(),
            ElevatedButton(
              onPressed: onComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: kOrange,
                foregroundColor: kWhite,
                minimumSize: const Size(double.infinity, 70),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text("Enter Cirq", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Icon(icon, color: kOrange, size: 24),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(color: kSub, fontSize: 15, height: 1.4))),
        ],
      ),
    );
  }
}
