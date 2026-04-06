import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../models/chat_models.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../widgets/pos_dialog.dart';

class ChatListView extends ConsumerWidget {
  const ChatListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatState = ref.watch(chatViewModelProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Inbox'),
            actions: [
              IconButton(
                icon: const Icon(Icons.group_add_outlined),
                onPressed: () => _showCreateCommunityDialog(context, ref),
                tooltip: 'Create Community',
              ),
              IconButton(
                icon: const Icon(Icons.person_add_outlined),
                onPressed: () {},
                tooltip: 'New Chat',
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search messages...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
          if (chatState.rooms.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 64, color: theme.disabledColor),
                    const SizedBox(height: 16),
                    const Text('No conversations yet'),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final room = chatState.rooms[index];
                    return _ModernChatTile(room: room)
                        .animate()
                        .fadeIn(delay: (index * 50).ms, duration: 300.ms)
                        .slideX(begin: 0.1, end: 0);
                  },
                  childCount: chatState.rooms.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showCreateCommunityDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    PosDialog.show(
      context: context,
      title: 'New Community',
      icon: Icons.groups_outlined,
      content: TextField(
        controller: nameController,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Community Name',
          hintText: 'e.g. Sales Team',
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
      ),
      actions: [
        PosDialogAction(
          label: 'Cancel',
          onPressed: () => Navigator.pop(context),
        ),
        PosDialogAction(
          label: 'Create',
          isPrimary: true,
          onPressed: () {
            if (nameController.text.isNotEmpty) {
              ref.read(chatViewModelProvider.notifier).createCommunity(nameController.text, []);
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}

class _ModernChatTile extends StatelessWidget {
  final ChatRoom room;

  const _ModernChatTile({required this.room});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStr = _formatTime(room.lastMessageTime);

    return InkWell(
      onTap: () => context.push('/chat/${room.id}', extra: room),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _buildAvatar(theme),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        room.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        timeStr,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: room.unreadCount > 0 
                              ? theme.colorScheme.primary 
                              : theme.textTheme.bodySmall?.color,
                          fontWeight: room.unreadCount > 0 ? FontWeight.bold : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room.lastMessage ?? 'No messages yet',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                          ),
                        ),
                      ),
                      if (room.unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            room.unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(ThemeData theme) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: room.type == ChatType.community
              ? [theme.colorScheme.primary, theme.colorScheme.secondary]
              : [theme.colorScheme.tertiary, theme.colorScheme.primary],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          room.type == ChatType.community ? Icons.groups_rounded : Icons.person_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.day == now.day && time.month == now.month && time.year == now.year) {
      return DateFormat.Hm().format(time);
    }
    return DateFormat.yMd().format(time);
  }
}
