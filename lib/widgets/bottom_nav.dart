import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/palette.dart';

class CirqBottomNav extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;

  const CirqBottomNav({
    super.key, 
    required this.selected, 
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 72,
            decoration: Palette.glassBox(
              radius: 32,
              fill: const Color(0xCC141210),
              border: const Color(0x40E8703A),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(Icons.auto_awesome_mosaic_rounded, 0, selected, onTap),
                _NavItem(Icons.explore_outlined, 1, selected, onTap),
                _NavAddButton(onTap: () => onTap(2)),
                _NavItem(Icons.forum_outlined, 3, selected, onTap),
                _NavItem(Icons.manage_accounts_outlined, 4, selected, onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final int index, selected;
  final ValueChanged<int> onTap;

  const _NavItem(this.icon, this.index, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final active = index == selected;
    return IconButton(
      icon: Icon(icon, color: active ? kOrange : kSub, size: 28),
      onPressed: () => onTap(index),
    );
  }
}

class _NavAddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _NavAddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [kOrangeL, kOrange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: Palette.orangeGlow(),
        ),
        child: const Icon(Icons.add_rounded, color: kWhite, size: 32),
      ),
    );
  }
}
