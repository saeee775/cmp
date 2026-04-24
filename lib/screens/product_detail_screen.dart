import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/palette.dart';
import '../models/chat.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/supabase_service.dart';
import '../state/cirq_state.dart';
import 'chat_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product prod;
  const ProductDetailScreen({super.key, required this.prod});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<CirqState>(context);
    
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Hero(
                  tag: prod.id, 
                  child: Image.network(
                    prod.imageUrl, 
                    height: 420, 
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 420,
                        color: kSurface,
                        child: const Center(child: CircularProgressIndicator(color: kOrange, strokeWidth: 2)),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 420,
                        color: kSurface,
                        child: const Center(child: Icon(Icons.image_not_supported_outlined, color: kSub, size: 50)),
                      );
                    },
                  ),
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
                        const SizedBox(),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(prod.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kText)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: kOrangeL), 
                        const SizedBox(width: 4), 
                        Text('Meetup: ${prod.campusLocation}', style: const TextStyle(color: kSub, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        _buildInfoChip(Icons.calendar_today_rounded, 'Bought in ${prod.purchaseYear}'),
                        const SizedBox(width: 10),
                        _buildInfoChip(prod.isNegotiable ? Icons.handshake_outlined : Icons.lock_outline_rounded, prod.isNegotiable ? 'Negotiable' : 'Fixed Price'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _SellerBrief(name: prod.sellerName, isVerified: prod.isSellerVerified),
                    const SizedBox(height: 24),
                    const Text('Item Condition', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kText)),
                    const SizedBox(height: 6),
                    Text(prod.condition, style: const TextStyle(color: kOrangeL, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 24),
                    if (prod.isSold)
                      Container(
                        margin: const EdgeInsets.only(top: 10, bottom: 20),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.red.withOpacity(0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.redAccent.withOpacity(0.5))),
                        child: const Row(
                          children: [
                            Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 20),
                            SizedBox(width: 10),
                            Text('This item has already been sold.', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    const Text('Full Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kText)),
                    const SizedBox(height: 8),
                    const Text('This is a verified listing. Guaranteed safe transaction within campus. DM for pickup location and timing.', style: TextStyle(color: kSub, height: 1.6)),
                    if (!prod.isSold && AuthService().currentUser?.id == prod.sellerId)
                      Padding(
                        padding: const EdgeInsets.only(top: 30),
                        child: ElevatedButton.icon(
                          onPressed: () => state.markAsSold(prod.id),
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('Mark as Sold'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.withOpacity(0.2),
                            foregroundColor: Colors.green,
                            minimumSize: const Size(double.infinity, 54),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Colors.green)),
                          ),
                        ),
                      ),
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
                    onPressed: prod.isSold ? null : () async { 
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
                      disabledBackgroundColor: kSurface.withOpacity(0.5),
                    ), 
                    child: const Text('Send Message'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: prod.isSold ? null : () { 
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
                      disabledBackgroundColor: kSub.withOpacity(0.2),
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

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: kOrangeL),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: kText, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SellerBrief extends StatelessWidget {
  final String name; 
  final bool isVerified;
  const _SellerBrief({required this.name, required this.isVerified});
  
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
              Row(
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: kText)),
                  if (isVerified) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified_rounded, size: 14, color: kOrangeL),
                  ],
                ],
              ),
              const Text('Verified Student', style: TextStyle(color: kSub, fontSize: 11)),
            ],
          ),
          const Spacer(),
          TextButton(onPressed: () {}, child: const Text('Visit Profile', style: TextStyle(color: kOrange, fontWeight: FontWeight.bold, fontSize: 12))),
        ],
      ),
    );
  }
}
