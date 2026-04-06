enum ChatType { peerToPeer, community }

class ChatMember {
  final String id;
  final String name;
  final String? avatarUrl;
  final String role; // e.g., 'Admin', 'Member'

  ChatMember({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.role = 'Member',
  });
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
    this.isRead = false,
  });
}

class ChatRoom {
  final String id;
  final String name;
  final String? lastMessage;
  final DateTime lastMessageTime;
  final ChatType type;
  final List<ChatMember> members;
  final String? avatarUrl;
  final int unreadCount;

  ChatRoom({
    required this.id,
    required this.name,
    this.lastMessage,
    required this.lastMessageTime,
    required this.type,
    required this.members,
    this.avatarUrl,
    this.unreadCount = 0,
  });
}
