import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/palette.dart';
import '../state/cirq_state.dart';
import '../widgets/search_bar.dart';
import '../widgets/glow_circle.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          const GlowCircle(top: -100, right: -50, color: Color(0x33E8703A)),
          const GlowCircle(bottom: -50, left: -50, color: Color(0x22F5956A)),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Search',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: kText,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CirqSearchBar(
                        onChanged: (v) => state.setSearch(v),
                        hint: 'What are you looking for?',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const _CategoryFilters(),
                const SizedBox(height: 20),
                Expanded(
                  child: _SearchResultsView(products: state.products),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters();

  static const categories = ['All', 'Books', 'Clothes', 'Electronics', 'Notes', 'Furniture'];

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: categories.map((cat) {
          final isSelected = state.selectedCategory == cat;
          return GestureDetector(
            onTap: () => state.setCategory(cat),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: Palette.glassBox(
                radius: 12,
                fill: isSelected ? kOrange.withOpacity(0.2) : Colors.transparent,
                border: isSelected ? kOrange : kBorder,
              ),
              child: Text(
                cat,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? kOrangeL : kSub,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SearchResultsView extends StatelessWidget {
  final List<dynamic> products;
  const _SearchResultsView({required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, color: kSub.withOpacity(0.2), size: 64),
            const SizedBox(height: 16),
            const Text(
              'No items found',
              style: TextStyle(color: kSub, fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final prod = products[index];
        return _SearchItemCard(prod: prod);
      },
    );
  }
}

class _SearchItemCard extends StatelessWidget {
  final dynamic prod;
  const _SearchItemCard({required this.prod});

  @override
  Widget build(BuildContext context) {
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
        height: 100,
        decoration: Palette.glassBox(
          radius: 18,
          fill: kSurface,
          border: kBorder,
        ),
        child: Row(
          children: [
            Container(
              width: 100,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.horizontal(left: Radius.circular(18)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
                child: Hero(
                  tag: 'search_${prod.id}',
                  child: Image.network(prod.imageUrl, fit: BoxFit.cover),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prod.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: kText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          prod.category,
                          style: const TextStyle(fontSize: 11, color: kSub),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          prod.price,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: kOrange,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: kOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            prod.condition.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: kOrangeL,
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
    );
  }
}
