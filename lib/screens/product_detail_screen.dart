import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/palette.dart';
import '../models/chat.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';
import '../state/cirq_state.dart';
import 'chat_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product prod;
  const ProductDetailScreen({super.key, required this.prod});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Hero(
                  tag: prod.id, 
                  child: Image.network(prod.imageUrl, height: 420, fit: BoxFit.cover),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(prod.price, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: kOrange)),
                        Row(
                          children: [
                            ...List.generate(5, (i) => Icon(Icons.star_rounded, size: 16, color: i < 4 ? kOrange : kSub)),
                            const SizedBox(width: 4), 
                            Text('(42 reviews)', style: const TextStyle(color: kSub, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(prod.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kText)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: kSub), 
                        const SizedBox(width: 4), 
                        Text(prod.collegeId.toUpperCase(), style: const TextStyle(color: kSub)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _SellerBrief(name: prod.sellerName),
                    const SizedBox(height: 24),
                    const Text('Item Condition', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kText)),
                    const SizedBox(height: 6),
                    Text(prod.condition, style: const TextStyle(color: kOrangeL, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 24),
                    const Text('Full Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kText)),
                    const SizedBox(height: 8),
                    const Text('This is a verified listing. Guaranteed safe transaction within campus. DM for pickup location and timing.', style: TextStyle(color: kSub, height: 1.6)),
                    const SizedBox(height: 120),
                  ]),
                ),
              ),
            ],
          ),
          Positioned(
            top: 50, 
            left: 20, 
            child: CircleAvatar(
              backgroundColor: Colors.black45, 
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: kWhite), 
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Positioned(
            bottom: 30, 
            left: 20, 
            right: 20, 
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async { 
                      final supabase = SupabaseService();
                      final user = supabase.client.auth.currentUser;
                      if (user == null) return;
                      
                      final convId = await supabase.getOrCreateConversation(
                        productId: prod.id, 
                        buyerId: user.id, 
                        sellerId: prod.sellerId,
                      );

                      final data = await supabase.client.from('conversations')
                        .select('*, products(title), buyer_profile:profiles!conversations_buyer_id_fkey(full_name, avatar_url), seller_profile:profiles!conversations_seller_id_fkey(full_name, avatar_url)')
                        .eq('id', convId)
                        .single();
                      
                      final conv = Conversation.fromJson(data, user.id);

                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ChatScreen(chat: conv)),
                        );
                      }
                    }, 
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kSurface, 
                      foregroundColor: kWhite, 
                      side: const BorderSide(color: kBorder), 
                      minimumSize: const Size(0, 60), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ), 
                    child: const Text('Send Message'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () { 
                      showDialog(
                        context: context, 
                        builder: (c) => AlertDialog(
                          backgroundColor: kSurface, 
                          title: const Text('Request Sent', style: TextStyle(color: kText)), 
                          content: const Text('Your purchase request has been sent to the seller.', style: TextStyle(color: kSub)), 
                          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Dismiss'))],
                        ),
                      );
                    }, 
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kOrange, 
                      foregroundColor: kWhite, 
                      minimumSize: const Size(0, 60), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ), 
                    child: const Text('Buy Now'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerBrief extends StatelessWidget {
  final String name; 
  const _SellerBrief({required this.name});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16), 
      decoration: Palette.glassBox(radius: 20, fill: const Color(0x10FFFFFF)), 
      child: Row(
        children: [
          CircleAvatar(radius: 24, backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${name.replaceAll(' ', '_')}')),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start, 
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: kText)),
              const Text('Trusted Seller • 4.9 ★', style: TextStyle(color: kSub, fontSize: 11)),
            ],
          ),
          const Spacer(),
          TextButton(onPressed: () {}, child: const Text('Visit Profile', style: TextStyle(color: kOrange, fontWeight: FontWeight.bold, fontSize: 12))),
        ],
      ),
    );
  }
}
