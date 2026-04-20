import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/palette.dart';

class CirqSearchBar extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final String hint;

  const CirqSearchBar({
    super.key, 
    this.onChanged,
    this.hint = 'Search books, gadgets...',
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26), 
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20), 
        child: Container(
          height: 50, 
          decoration: Palette.glassBox(
            radius: 26, 
            fill: const Color(0x40E8703A), 
            border: const Color(0x60E8703A),
          ),
          child: TextField(
            onChanged: onChanged, 
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: kText), 
            decoration: InputDecoration(
              hintText: hint, 
              hintStyle: const TextStyle(fontSize: 13, color: kSub), 
              prefixIcon: const Icon(Icons.search_rounded, color: kOrange, size: 21), 
              border: InputBorder.none, 
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ),
    );
  }
}
