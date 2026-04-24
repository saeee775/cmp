import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/palette.dart';
import '../state/cirq_state.dart';
import 'product_detail_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final listings = Provider.of<CirqState>(context).myListings;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Your Listings', style: TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: listings.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: listings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, i) => _ListingTile(listings[i]),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, color: kSub.withOpacity(0.3), size: 64),
          const SizedBox(height: 16),
          const Text('No listings yet', style: TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Items you list for sale will appear here.', style: TextStyle(color: kSub, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ListingTile extends StatelessWidget {
  final dynamic prod;
  const _ListingTile(this.prod);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProductDetailScreen(prod: prod)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: Palette.glassBox(radius: 20, fill: kSurface, border: kBorder),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(prod.imageUrl, width: 70, height: 70, fit: BoxFit.cover),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(prod.title, style: const TextStyle(color: kText, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(prod.price, style: const TextStyle(color: kOrange, fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: prod.isSold ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: prod.isSold ? Colors.redAccent.withOpacity(0.5) : Colors.green.withOpacity(0.5)),
                    ),
                    child: Text(
                      prod.isSold ? 'SOLD' : 'AVAILABLE',
                      style: TextStyle(color: prod.isSold ? Colors.redAccent : Colors.green, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: kSub),
          ],
        ),
      ),
    );
  }
}
