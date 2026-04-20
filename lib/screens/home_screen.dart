import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/palette.dart';
import '../state/cirq_state.dart';
import '../widgets/search_bar.dart';
import '../widgets/glow_circle.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          const GlowCircle(top: -60, left: -60, color: Color(0x55E8703A)),
          const GlowCircle(top: 300, right: -80, color: Color(0x40F5956A)),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 56)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _Header(
                    collegeName: state.currentCollege.name,
                    isCityView: state.isCityView,
                    onViewToggle: (val) => state.toggleCityView(val),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: CirqSearchBar(onChanged: (v) => state.setSearch(v)),
                ),
              ),
              const SliverToBoxAdapter(child: _SectionLabel('Explore Categories', topPad: 28)),
              const SliverToBoxAdapter(child: _CategoryScroll()),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 26, 20, 0),
                  child: _FeaturedCard(),
                ),
              ),
              SliverToBoxAdapter(
                child: _SectionLabel(
                  state.selectedCategory == 'All' 
                      ? (state.isCityView ? 'All Nagpur Listings' : 'Recent in ${state.currentCollege.name}') 
                      : state.selectedCategory, 
                  topPad: 28,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),
              const _ProductGrid(),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String collegeName;
  final bool isCityView;
  final ValueChanged<bool> onViewToggle;

  const _Header({
    required this.collegeName, 
    required this.isCityView, 
    required this.onViewToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cirq', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -1.2, color: kText)),
            Row(
              children: [
                Text(collegeName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kOrange)),
                const SizedBox(width: 8),
                const Text('•', style: TextStyle(color: kSub)),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => onViewToggle(!isCityView),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: Palette.glassBox(radius: 12, fill: isCityView ? kOrange.withOpacity(0.2) : Colors.transparent, border: isCityView ? kOrange : kSub),
                    child: Text(
                      isCityView ? 'City View' : 'Campus View',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isCityView ? kOrangeL : kSub),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const Spacer(),
        _IconBadge(Icons.notifications_outlined, onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No new notifications'), behavior: SnackBarBehavior.floating));
        }),
      ],
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _IconBadge(this.icon, {required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(width: 44, height: 44, decoration: Palette.glassBox(radius: 22, fill: const Color(0x15FFFFFF)), child: Center(child: Stack(children: [
      Icon(icon, color: kText, size: 22),
      Positioned(right: 0, top: 0, child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: kOrange, shape: BoxShape.circle))),
    ]))));
  }
}

class _SectionLabel extends StatelessWidget {
  final String text; final double topPad;
  const _SectionLabel(this.text, {this.topPad = 22});
  @override
  Widget build(BuildContext context) {
    return Padding(padding: EdgeInsets.fromLTRB(20, topPad, 20, 0), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kText)),
      const Text('See all →', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: kOrange)),
    ]));
  }
}

class _CategoryScroll extends StatelessWidget {
  const _CategoryScroll();
  static const _cats = [('All', Icons.grid_view_rounded), ('Books', Icons.menu_book_rounded), ('Clothes', Icons.checkroom_rounded), ('Electronics', Icons.devices_rounded), ('Notes', Icons.notes_rounded)];
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 106, child: ListView.separated(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(20, 14, 20, 8), itemCount: _cats.length, separatorBuilder: (_, __) => const SizedBox(width: 14), itemBuilder: (_, i) => _CategoryItem(_cats[i].$1, _cats[i].$2)));
  }
}

class _CategoryItem extends StatelessWidget {
  final String label; final IconData icon;
  const _CategoryItem(this.label, this.icon);
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    final active = state.selectedCategory == label;
    return GestureDetector(onTap: () => state.setCategory(label), child: Column(children: [
      AnimatedContainer(duration: const Duration(milliseconds: 200), width: 60, height: 60, decoration: Palette.glassBox(radius: 18, fill: active ? const Color(0x40E8703A) : const Color(0x22FFFFFF), border: active ? kOrange : const Color(0x30FFFFFF)), child: Icon(icon, color: active ? kOrange : kText, size: 24)),
      const SizedBox(height: 7),
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: active ? kOrange : kSub)),
    ]));
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard();
  @override
  Widget build(BuildContext context) {
    return Container(height: 172, decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(colors: [Color(0xFF2A2118), Color(0xFF1A1410)]), border: Border.all(color: const Color(0xFF3A3028))), child: Stack(children: [
      Positioned(right: 16, top: 14, bottom: 14, child: Container(width: 118, decoration: Palette.glassBox(radius: 20, fill: const Color(0x50E8703A)), child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network('https://picsum.photos/seed/cirqfx7/236/280', fit: BoxFit.cover)))),
      Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: Palette.glassBox(radius: 20, fill: const Color(0x40E8703A)), child: const Text('For Students ✦', style: TextStyle(fontSize: 10, color: kOrangeL, fontWeight: FontWeight.bold))),
        const SizedBox(height: 10),
        const Text('Find deals\nnear you', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kText, height: 1.1)),
        const SizedBox(height: 8),
        const Text('Verified Listings Only', style: TextStyle(fontSize: 12, color: kSub, fontWeight: FontWeight.w500)),
      ])),
    ]));
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid();
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    
    if (state.isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: kOrange),
        ),
      );
    }

    final products = state.products;
    if (products.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_2_outlined, color: kSub.withOpacity(0.3), size: 64),
              const SizedBox(height: 16),
              const Text('No listings found yet', style: TextStyle(color: kSub, fontSize: 16)),
              if (!state.isCityView)
                TextButton(
                  onPressed: () => state.toggleCityView(true),
                  child: const Text('Try City View', style: TextStyle(color: kOrange)),
                ),
            ],
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.65,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, i) => _ProductCard(products[i]), 
          childCount: products.length,
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final dynamic prod;
  const _ProductCard(this.prod);
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context, listen: false);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(prod: prod),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(22), border: Border.all(color: kBorder), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Stack(children: [
            Positioned.fill(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), child: Hero(tag: prod.id, child: Image.network(prod.imageUrl, fit: BoxFit.cover)))),
            Positioned(top: 9, right: 9, child: GestureDetector(onTap: () => state.toggleFavorite(prod.id), child: CircleAvatar(backgroundColor: prod.isFavorite ? kOrange : Colors.black45, radius: 16, child: Icon(prod.isFavorite ? Icons.favorite_rounded : Icons.favorite_outline, size: 16, color: kWhite)))),
          ])),
          Padding(padding: const EdgeInsets.all(11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(prod.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kText)),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(prod.price, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: kOrange)),
              Flexible(child: Text(prod.collegeId.toUpperCase(), style: const TextStyle(fontSize: 8, color: kSub), overflow: TextOverflow.ellipsis)),
            ]),
          ])),
        ]),
      ),
    );
  }
}
