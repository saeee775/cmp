import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/palette.dart';
import '../state/cirq_state.dart';
import '../services/auth_service.dart';
import 'my_listings_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    final college = state.currentCollege;
    final userName = state.userName;
    final userEmail = state.userEmail;
    final userId = AuthService().currentUser?.id ?? 'anon';

    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SizedBox(height: 60),
            CircleAvatar(
              radius: 54, 
              backgroundColor: kOrange, 
              child: CircleAvatar(
                radius: 50, 
                backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$userId'),
              ),
            ),
            const SizedBox(height: 16),
            Text(userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kText)),
            Text(userEmail, style: const TextStyle(color: kSub, fontSize: 13)),
            const SizedBox(height: 4),
            Text('Verified at ${college.name}', style: const TextStyle(color: kOrangeL, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            _StatRow(),
            const SizedBox(height: 48),
            _ProfileMenuTile(
              icon: Icons.person_outline_rounded, 
              label: 'Edit Profile', 
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                );
              },
            ),
            _ProfileMenuTile(
              icon: Icons.history_rounded, 
              label: 'Your Listings', 
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyListingsScreen()),
                );
              },
            ),
            _ProfileMenuTile(
              icon: Icons.favorite_border_rounded, 
              label: 'Saved Items', 
              onTap: () {
                state.setSearch('');
                state.setTab(1);
              },
            ),
            _ProfileMenuTile(
              icon: Icons.verified_user_outlined, 
              label: 'Verification Status', 
              onTap: () {},
              trailing: const Text('LEVEL 1', style: TextStyle(color: kOrangeL, fontWeight: FontWeight.bold, fontSize: 10)),
            ),
            const SizedBox(height: 24),
            _ProfileMenuTile(
              icon: Icons.logout_rounded, 
              label: 'Sign Out', 
              color: Colors.redAccent.withOpacity(0.8),
              onTap: () => AuthService().signOut(),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _StatRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly, 
      children: [
        _Stat('₹0', 'Earned'), 
        _Stat('0', 'Sold'), 
        _Stat('5.0 ★', 'Rating'),
      ],
    );
  }

  Widget _Stat(String a, String b) => Column(children: [Text(a, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kOrange)), Text(b, style: const TextStyle(fontSize: 10, color: kSub))]);
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? color;

  const _ProfileMenuTile({required this.icon, required this.label, required this.onTap, this.trailing, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: Palette.glassBox(radius: 18, fill: const Color(0x10FFFFFF), border: kBorder),
      child: ListTile(
        leading: Icon(icon, color: color ?? kWhite, size: 20),
        title: Text(label, style: TextStyle(color: color ?? kText, fontSize: 14, fontWeight: FontWeight.w600)),
        trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: kSub),
        onTap: onTap,
      ),
    );
  }
}
