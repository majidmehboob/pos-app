import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_models.dart';
import 'dart:async';

class ChatState {
  final List<ChatRoom> rooms;
  final Map<String, List<ChatMessage>> messages; // roomId -> list of messages
  final bool isLoading;

  ChatState({
    this.rooms = const [],
    this.messages = const {},
    this.isLoading = false,
  });

  ChatState copyWith({
    List<ChatRoom>? rooms,
    Map<String, List<ChatMessage>>? messages,
    bool? isLoading,
  }) {
    return ChatState(
      rooms: rooms ?? this.rooms,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ChatViewModel extends StateNotifier<ChatState> {
  ChatViewModel() : super(ChatState()) {
    _loadInitialData();
  }

  void _loadInitialData() {
    // Mocking initial data for UI development
    final mockRooms = [
      ChatRoom(
        id: '1',
        name: 'Team Alpha',
        lastMessage: 'Let\'s start the inventory check.',
        lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
        type: ChatType.community,
        members: [
          ChatMember(id: 'u1', name: 'John Admin', role: 'Admin'),
          ChatMember(id: 'u2', name: 'Alice Worker'),
        ],
        unreadCount: 3,
      ),
      ChatRoom(
        id: '2',
        name: 'Alice Worker',
        lastMessage: 'Got it, thanks!',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
        type: ChatType.peerToPeer,
        members: [
          ChatMember(id: 'u2', name: 'Alice Worker'),
        ],
      ),
      ChatRoom(
        id: '3',
        name: 'Night Shift Crew',
        lastMessage: 'Who is covering tonight?',
        lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
        type: ChatType.community,
        members: [],
        unreadCount: 12,
      ),
    ];

    state = state.copyWith(rooms: mockRooms);
  }

  void sendMessage(String roomId, String content, String senderId, String senderName) {
    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      senderName: senderName,
      content: content,
      timestamp: DateTime.now(),
    );

    final currentMessages = Map<String, List<ChatMessage>>.from(state.messages);
    final roomMessages = List<ChatMessage>.from(currentMessages[roomId] ?? []);
    roomMessages.insert(0, newMessage); // Add at top (reversed list for WhatsApp feel)
    currentMessages[roomId] = roomMessages;

    // Update last message in room list
    final updatedRooms = state.rooms.map((room) {
      if (room.id == roomId) {
        return ChatRoom(
          id: room.id,
          name: room.name,
          lastMessage: content,
          lastMessageTime: DateTime.now(),
          type: room.type,
          members: room.members,
          avatarUrl: room.avatarUrl,
          unreadCount: 0,
        );
      }
      return room;
    }).toList();

    state = state.copyWith(messages: currentMessages, rooms: updatedRooms);
  }

  void createCommunity(String name, List<ChatMember> initialMembers) {
    final newRoom = ChatRoom(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      lastMessage: 'Community created',
      lastMessageTime: DateTime.now(),
      type: ChatType.community,
      members: initialMembers,
    );
    state = state.copyWith(rooms: [newRoom, ...state.rooms]);
  }
}

final chatViewModelProvider = StateNotifierProvider<ChatViewModel, ChatState>((ref) {
  return ChatViewModel();
});
