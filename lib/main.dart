import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const CirqApp());
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  PALETTE — dark charcoal + warm orange + glass              ║
// ╚══════════════════════════════════════════════════════════════╝

const kBg       = Color(0xFF141210); // Near-black warm
const kSurface  = Color(0xFF1E1C19); // Dark charcoal card
const kGlass    = Color(0xFF2A2720); // Slightly lighter glass surface
const kOrange   = Color(0xFFE8703A); // Warm orange accent
const kOrangeL  = Color(0xFFF5956A); // Light orange (highlights)
const kWhite    = Color(0xFFFFFFFF);
const kText     = Color(0xFFF0EBE3); // Warm off-white text
const kSub      = Color(0xFF8A8178); // Muted warm grey
const kBorder   = Color(0xFF2F2C28); // Subtle border

// Glass container helper
BoxDecoration glassBox({
  double radius = 20,
  Color fill = const Color(0x28FFFFFF),
  Color border = const Color(0x40FFFFFF),
  double borderWidth = 1.0,
  List<BoxShadow>? shadows,
}) =>
    BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border, width: borderWidth),
      boxShadow: shadows,
    );

// Soft glow shadow for orange elements
List<BoxShadow> orangeGlow({double intensity = 0.35}) => [
  BoxShadow(
    color: Color.fromRGBO(232, 112, 58, intensity),
    blurRadius: 22,
    offset: const Offset(0, 8),
  ),
];

// ╔══════════════════════════════════════════════════════════════╗
// ║  APP ROOT                                                     ║
// ╚══════════════════════════════════════════════════════════════╝

class CirqApp extends StatelessWidget {
  const CirqApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cirq',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        fontFamily: 'Roboto',
      ),
      home: const CirqShell(),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  SHELL                                                        ║
// ╚══════════════════════════════════════════════════════════════╝

class CirqShell extends StatefulWidget {
  const CirqShell({super.key});
  @override
  State<CirqShell> createState() => _CirqShellState();
}

class _CirqShellState extends State<CirqShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Stack(
            children: [
              // ── Ambient glow blobs so BackdropFilter has something to blur ──
              Positioned(
                top: -60, left: -60,
                child: Container(
                  width: 280, height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [const Color(0x55E8703A), const Color(0x00E8703A)],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 300, right: -80,
                child: Container(
                  width: 240, height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [const Color(0x40F5956A), const Color(0x00F5956A)],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 680, left: -50,
                child: Container(
                  width: 200, height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [const Color(0x35E8703A), const Color(0x00E8703A)],
                    ),
                  ),
                ),
              ),
              const Positioned.fill(child: _HomeBody()),
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: _BottomNav(selected: _tab, onTap: (i) => setState(() => _tab = i)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  HOME BODY                                                    ║
// ╚══════════════════════════════════════════════════════════════╝

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 56)),
        const SliverToBoxAdapter(
          child: Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: _Header()),
        ),
        const SliverToBoxAdapter(
          child: Padding(padding: EdgeInsets.fromLTRB(20, 18, 20, 0), child: _SearchBar()),
        ),
        const SliverToBoxAdapter(child: _SectionLabel('Categories', topPad: 28)),
        const SliverToBoxAdapter(child: _CategoryScroll()),
        const SliverToBoxAdapter(
          child: Padding(padding: EdgeInsets.fromLTRB(20, 26, 20, 0), child: _FeaturedCard()),
        ),
        const SliverToBoxAdapter(child: _SectionLabel('Recently Listed', topPad: 28)),
        const SliverToBoxAdapter(child: SizedBox(height: 14)),
        const _ProductGrid(),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  HEADER                                                       ║
// ╚══════════════════════════════════════════════════════════════╝

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cirq',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.2,
                color: kText,
              ),
            ),
            Text(
              'Your campus thrift store',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: kSub,
              ),
            ),
          ],
        ),
        const Spacer(),
        // Glass avatar
        ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0x30FFFFFF),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x50FFFFFF), width: 1),
              ),
              child: const Icon(Icons.person_outline_rounded, color: kText, size: 22),
            ),
          ),
        ),
      ],
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  SEARCH BAR — glass pill                                     ║
// ╚══════════════════════════════════════════════════════════════╝

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 50,
          decoration: glassBox(
            radius: 26,
            // Stronger orange tint so glass reads clearly over the blob
            fill: const Color(0x40E8703A),
            border: const Color(0x60E8703A),
          ),
          child: TextField(
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: kText),
            decoration: InputDecoration(
              hintText: 'Search books, clothes, gadgets...',
              hintStyle: TextStyle(
                fontSize: 13,
                color: kSub,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 18, right: 10),
                child: Icon(Icons.search_rounded, color: kOrange, size: 21),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(26),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
              filled: true,
              fillColor: Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  SECTION LABEL                                               ║
// ╚══════════════════════════════════════════════════════════════╝

class _SectionLabel extends StatelessWidget {
  final String text;
  final double topPad;
  const _SectionLabel(this.text, {this.topPad = 22});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, topPad, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: kText,
            ),
          ),
          Text(
            'See all →',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: kOrange,
            ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  CATEGORY SCROLL — fixed overflow                            ║
// ╚══════════════════════════════════════════════════════════════╝

class _CategoryScroll extends StatelessWidget {
  const _CategoryScroll();

  static const _cats = [
    (Icons.menu_book_rounded,  'Books'),
    (Icons.checkroom_rounded,  'Clothes'),
    (Icons.devices_rounded,    'Electronics'),
    (Icons.notes_rounded,      'Notes'),
    (Icons.category_rounded,   'Others'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Fixed height = icon container(60) + gap(7) + text(14) + top/bottom padding(22) = 103
      height: 106,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
        itemCount: _cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => _CategoryItem(_cats[i].$1, _cats[i].$2),
      ),
    );
  }
}

class _CategoryItem extends StatefulWidget {
  final IconData icon;
  final String label;
  const _CategoryItem(this.icon, this.label, {super.key});
  @override
  State<_CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<_CategoryItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {},
      child: AnimatedScale(
        scale: _pressed ? 0.91 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 60,
                  height: 60,
                  decoration: glassBox(
                    radius: 18,
                    fill: _pressed
                        ? const Color(0x40E8703A)
                        : const Color(0x22FFFFFF),
                    border: _pressed
                        ? const Color(0x80E8703A)
                        : const Color(0x30FFFFFF),
                  ),
                  child: Icon(widget.icon, size: 24, color: _pressed ? kOrange : kText),
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: kSub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  FEATURED CARD — orange glow + glass                         ║
// ╚══════════════════════════════════════════════════════════════╝

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 172,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF2A2118), Color(0xFF1A1410)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF3A3028), width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0xFF080604), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Orange glow blob behind everything
            Positioned(
              top: -60, right: -40,
              child: Container(
                width: 200, height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0x55E8703A),
                      const Color(0x00E8703A),
                    ],
                  ),
                ),
              ),
            ),

            // Right: glass image panel
            Positioned(
              right: 16, top: 14, bottom: 14,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    width: 118,
                    decoration: BoxDecoration(
                      // Stronger orange-tinted glass
                      color: const Color(0x50E8703A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0x80E8703A), width: 1.2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        'https://picsum.photos/seed/cirqfx7/236/280',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.shopping_bag_outlined, color: kOrange, size: 36),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Left: text
            Positioned(
              left: 20, top: 0, bottom: 0, right: 150,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Glass badge
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0x40E8703A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0x60E8703A), width: 1),
                        ),
                        child: const Text(
                          'For Students ✦',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: kOrangeL,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Find deals\nnear you',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: kText,
                      height: 1.15,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Affordable.\nStudent-friendly.',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: kSub,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  PRODUCT GRID                                                ║
// ╚══════════════════════════════════════════════════════════════╝

class _ProductGrid extends StatelessWidget {
  const _ProductGrid();

  static const _products = [
    _Prod('Engineering Mathematics R.D. Sharma', '₹280',   'Like New',    'BITS Pilani',  'https://picsum.photos/seed/rd111/300/380'),
    _Prod('Beige Oversized Linen Shirt',         '₹450',   'Used – Good', 'IIT Delhi',    'https://picsum.photos/seed/li222/300/380'),
    _Prod('boAt Bassheads 100 Earphones',        '₹350',   'Used – Good', 'NIT Trichy',   'https://picsum.photos/seed/bo333/300/380'),
    _Prod('PW NEET Notes (Full Set)',             '₹200',   'Like New',    'Christ Univ.', 'https://picsum.photos/seed/pw444/300/380'),
    _Prod('IKEA Desk Lamp — White',              '₹600',   'Used – Good', 'Delhi Univ.',  'https://picsum.photos/seed/ik555/300/380'),
    _Prod('Fossil Analog Watch',                 '₹2,500', 'Like New',    'SRCC Delhi',   'https://picsum.photos/seed/fo666/300/380'),
  ];

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.64,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, i) => _ProductCard(_products[i]),
          childCount: _products.length,
        ),
      ),
    );
  }
}

class _Prod {
  final String title, price, condition, college, imageUrl;
  const _Prod(this.title, this.price, this.condition, this.college, this.imageUrl);
}

class _ProductCard extends StatefulWidget {
  final _Prod prod;
  const _ProductCard(this.prod, {super.key});
  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _liked   = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {},
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: kBorder, width: 1),
            boxShadow: const [
              BoxShadow(color: Color(0xFF080604), blurRadius: 14, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image ────────────────────────────────────────
              Expanded(
                flex: 13,
                child: Stack(
                  children: [
                    SizedBox.expand(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                        child: Image.network(
                          widget.prod.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: kGlass,
                            child: const Icon(Icons.image_not_supported_outlined,
                                color: kBorder, size: 30),
                          ),
                        ),
                      ),
                    ),

                    // Condition badge — glass
                    Positioned(
                      top: 9, left: 9,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0x70000000),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0x30FFFFFF), width: 0.8),
                            ),
                            child: Text(
                              widget.prod.condition,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: kOrangeL,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Wishlist button — glass circle
                    Positioned(
                      top: 9, right: 9,
                      child: GestureDetector(
                        onTap: () => setState(() => _liked = !_liked),
                        child: ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutBack,
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _liked
                                    ? const Color(0xD0E8703A)
                                    : const Color(0x60000000),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _liked
                                      ? kOrange
                                      : const Color(0x40FFFFFF),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                _liked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                                size: 15,
                                color: kWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Text area ────────────────────────────────────
              Expanded(
                flex: 7,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.prod.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: kText,
                          height: 1.3,
                          letterSpacing: -0.2,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.prod.price,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: kOrange,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              widget.prod.college,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                                color: kSub,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  BOTTOM NAVIGATION BAR — glass                              ║
// ╚══════════════════════════════════════════════════════════════╝

class _BottomNav extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: const Color(0xCC141210),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0x55E8703A), width: 1),
              boxShadow: const [
                BoxShadow(color: Color(0xCC000000), blurRadius: 24, offset: Offset(0, 10)),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_rounded,                 index: 0, selected: selected, onTap: onTap),
                _NavItem(icon: Icons.search_rounded,               index: 1, selected: selected, onTap: onTap),
                _NavAddButton(onTap: () => onTap(2)),
                _NavItem(icon: Icons.chat_bubble_outline_rounded,  index: 3, selected: selected, onTap: onTap),
                _NavItem(icon: Icons.person_outline_rounded,       index: 4, selected: selected, onTap: onTap),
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
  const _NavItem({required this.icon, required this.index, required this.selected, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    final active = index == selected;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0x30E8703A) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon, size: 24, color: active ? kOrange : kSub),
      ),
    );
  }
}

class _NavAddButton extends StatefulWidget {
  final VoidCallback onTap;
  const _NavAddButton({required this.onTap, super.key});
  @override
  State<_NavAddButton> createState() => _NavAddButtonState();
}

class _NavAddButtonState extends State<_NavAddButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutBack,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kOrangeL, kOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: orangeGlow(),
          ),
          child: const Icon(Icons.add_rounded, color: kWhite, size: 28),
        ),
      ),
    );
  }
}
