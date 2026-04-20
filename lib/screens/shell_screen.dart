import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/cirq_state.dart';
import '../widgets/bottom_nav.dart';
import '../core/palette.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'add_listing_screen.dart';
import 'messages_screen.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _getBody(state.currentTab),
                ),
              ),
              Positioned(
                bottom: 0, 
                left: 0, 
                right: 0, 
                child: CirqBottomNav(
                  selected: state.currentTab, 
                  onTap: (i) => state.setTab(i),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getBody(int index) {
    switch (index) {
      case 0: return const HomeScreen(key: ValueKey('home'));
      case 1: return const SearchScreen(key: ValueKey('search'));
      case 2: return const AddListingScreen(key: ValueKey('add'));
      case 3: return const MessagesScreen(key: ValueKey('messages'));
      case 4: return const ProfileScreen(key: ValueKey('profile'));
      default: return const HomeScreen();
    }
  }
}
