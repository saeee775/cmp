import 'package:flutter/material.dart';
import '../core/palette.dart';
import '../models/chat.dart';
import '../services/supabase_service.dart';

class ChatScreen extends StatefulWidget {
  final Conversation chat;
  const ChatScreen({super.key, required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgController = TextEditingController();
  final _supabase = SupabaseService();

  Future<void> _sendMsg() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    
    _msgController.clear();
    
    final user = _supabase.client.auth.currentUser;
    if (user == null) return;

    await _supabase.sendMessage(
      conversationId: widget.chat.id,
      senderId: user.id,
      content: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(radius: 18, backgroundImage: NetworkImage(widget.chat.otherUserAvatar!)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.chat.otherUserName!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kText)),
                Text(widget.chat.productTitle ?? 'Product', style: const TextStyle(fontSize: 10, color: kOrangeL, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert_rounded, color: kSub), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase.getMessagesStream(widget.chat.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: kOrange));
                }
                
                final rawMsgs = snapshot.data ?? [];
                final currentUserId = _supabase.client.auth.currentUser!.id;
                final messages = rawMsgs.map((m) => ChatMessage.fromJson(m, currentUserId)).toList();

                if (messages.isEmpty) {
                  return const Center(child: Text('Start the conversation!', style: TextStyle(color: kSub)));
                }

                return ListView.builder(
                  reverse: true, // Show newest at bottom, but stream is ordered, so we might need logic
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    // Reverse logical index for reverse: true
                    final msg = messages[messages.length - 1 - i];
                    return _ChatBubble(msg: msg);
                  },
                );
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 20, MediaQuery.of(context).padding.bottom + 10),
      decoration: BoxDecoration(
        color: kBg,
        border: Border(top: BorderSide(color: kBorder.withOpacity(0.5))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: Palette.glassBox(radius: 20, fill: kSurface, border: kBorder),
              child: TextField(
                controller: _msgController,
                style: const TextStyle(color: kText, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: kSub, fontSize: 13),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _sendMsg,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: kOrange, shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded, color: kWhite, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage msg;
  const _ChatBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    bool isMe = msg.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? kOrange : kSurface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 20 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 20),
          ),
          border: isMe ? null : Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              msg.content,
              style: TextStyle(color: isMe ? kWhite : kText, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              '${msg.createdAt.hour}:${msg.createdAt.minute.toString().padLeft(2, '0')}',
              style: TextStyle(color: (isMe ? kWhite : kSub).withOpacity(0.6), fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}
