import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/palette.dart';
import '../models/chat.dart';
import '../services/supabase_service.dart';
import '../widgets/glow_circle.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _supabase = SupabaseService();
  List<Conversation> _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    final user = _supabase.client.auth.currentUser;
    if (user == null) return;
    
    final data = await _supabase.fetchConversations(user.id);
    if (mounted) {
      setState(() {
        _conversations = data.map((j) => Conversation.fromJson(j, user.id)).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          const GlowCircle(top: -100, right: -50, color: Color(0x33E8703A)),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Messages', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kText, letterSpacing: -0.8)),
                      Text('Chats with buyers and sellers', style: TextStyle(fontSize: 14, color: kSub)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: _loading 
                    ? const Center(child: CircularProgressIndicator(color: kOrange))
                    : _conversations.isEmpty
                      ? const Center(child: Text('No messages yet', style: TextStyle(color: kSub)))
                      : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: _conversations.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final chat = _conversations[index];
                          return _MessageListItem(chat: chat);
                        },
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

class _MessageListItem extends StatelessWidget {
  final Conversation chat;
  const _MessageListItem({required this.chat});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChatScreen(chat: chat)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: Palette.glassBox(radius: 20, fill: kSurface, border: kBorder),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: NetworkImage(chat.otherUserAvatar!),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        chat.otherUserName!,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kText),
                      ),
                      Text(
                        'Just now', // Placeholder for timestamp logic
                        style: const TextStyle(fontSize: 10, color: kSub, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat.lastMessage ?? 'Started a conversation',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: kSub),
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

