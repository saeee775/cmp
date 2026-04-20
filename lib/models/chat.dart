class Conversation {
  final String id;
  final String productId;
  final String buyerId;
  final String sellerId;
  final String? lastMessage;
  final DateTime updatedAt;
  final String? productTitle;
  final String? otherUserName;
  final String? otherUserAvatar;

  Conversation({
    required this.id,
    required this.productId,
    required this.buyerId,
    required this.sellerId,
    this.lastMessage,
    required this.updatedAt,
    this.productTitle,
    this.otherUserName,
    this.otherUserAvatar,
  });

  factory Conversation.fromJson(Map<String, dynamic> json, String currentUserId) {
    // Determine the "other" user
    final isBuyer = json['buyer_id'] == currentUserId;
    final otherProfile = isBuyer ? json['seller_profile'] : json['buyer_profile'];
    
    return Conversation(
      id: json['id'],
      productId: json['product_id'],
      buyerId: json['buyer_id'],
      sellerId: json['seller_id'],
      lastMessage: json['last_message'],
      updatedAt: DateTime.parse(json['updated_at']),
      productTitle: json['products']?['title'],
      otherUserName: otherProfile?['full_name'] ?? 'Student',
      otherUserAvatar: otherProfile?['avatar_url'] ?? 'https://i.pravatar.cc/150?u=${json['id']}',
    );
  }
}

class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final DateTime createdAt;
  final bool isMe;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.createdAt,
    required this.isMe,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, String currentUserId) {
    return ChatMessage(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      content: json['content'],
      createdAt: DateTime.parse(json['created_at']),
      isMe: json['sender_id'] == currentUserId,
    );
  }
}
