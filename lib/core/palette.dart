import 'package:flutter/material.dart';

const kBg       = Color(0xFF141210);
const kSurface  = Color(0xFF1E1C19);
const kGlass    = Color(0xFF2A2720);
const kOrange   = Color(0xFFE8703A);
const kOrangeL  = Color(0xFFF5956A);
const kWhite    = Color(0xFFFFFFFF);
const kText     = Color(0xFFF0EBE3);
const kSub      = Color(0xFF8A8178);
const kBorder   = Color(0xFF2F2C28);

class Palette {
  static BoxDecoration glassBox({
    double radius = 20, 
    Color fill = const Color(0x28FFFFFF), 
    Color border = const Color(0x40FFFFFF), 
    double borderWidth = 1.0, 
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: fill, 
      borderRadius: BorderRadius.circular(radius), 
      border: Border.all(color: border, width: borderWidth), 
      boxShadow: shadows,
    );
  }

  static List<BoxShadow> orangeGlow({double intensity = 0.35}) {
    return [
      BoxShadow(color: Color.fromRGBO(232, 112, 58, intensity), blurRadius: 22, offset: const Offset(0, 8)),
    ];
  }
}
