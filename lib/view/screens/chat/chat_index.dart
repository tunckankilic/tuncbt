import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tuncbt/core/models/user_model.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/chat/chat_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:tuncbt/view/screens/chat/chat_bindings.dart';

/// Chat index per DESIGN_SPEC: r20 list tiles, avatar 44, primary unread
/// pill, §4 empty state.
class ChatIndexScreen extends StatelessWidget {
  static const routeName = '/chat-index';

  const ChatIndexScreen({super.key});

  Future<void> _markAsRead(String otherUserId) async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .collection('chats')
          .doc(otherUserId)
          .update({
        'unreadCount': 0,
      });
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  Future<void> _startNewChat(BuildContext context) async {
    // Takım üyelerini getir ve sohbet başlat
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .get();

    if (!userDoc.exists) return;

    final userData = UserModel.fromFirestore(userDoc);
    if (userData.teamId == null) return;

    // Takım üyelerini listele
    final teamMembers = await FirebaseFirestore.instance
        .collection('users')
        .where('teamId', isEqualTo: userData.teamId)
        .where(FieldPath.documentId, isNotEqualTo: currentUser.uid)
        .get();

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.newChat),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: teamMembers.docs.length,
            itemBuilder: (context, index) {
              final member = UserModel.fromFirestore(teamMembers.docs[index]);
              return ListTile(
                leading: _avatar(context, member, radius: 20),
                title: Text(member.name),
                subtitle: Text(member.position),
                onTap: () {
                  Navigator.pop(context);
                  Get.to(
                    () => ChatScreen(receiver: member),
                    binding: ChatBindings(),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  static Widget _avatar(BuildContext context, UserModel user,
      {double radius = 22}) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.surfaceContainerHighest,
      backgroundImage: user.imageUrl.isNotEmpty
          ? CachedNetworkImageProvider(user.imageUrl)
          : null,
      child: user.imageUrl.isEmpty
          ? Icon(Icons.person, color: scheme.onSurfaceVariant)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.messages),
      ),
      body: _buildChatsTab(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _startNewChat(context),
        child: const Icon(Icons.add_comment_outlined),
      ),
    );
  }

  Widget _buildChatsTab() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .collection('chats')
          .orderBy('lastMessageTime', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(context);
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              itemCount: snapshot.data!.docs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final chatDoc = snapshot.data!.docs[index];
                final chatData = chatDoc.data() as Map<String, dynamic>;
                final otherUserId = chatDoc.id;
                final unreadCount = chatData['unreadCount'] as int? ?? 0;
                final lastMessage = chatData['lastMessage'] as String? ?? '';
                final lastMessageTime =
                    (chatData['lastMessageTime'] as Timestamp?)?.toDate();

                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('users')
                      .doc(otherUserId)
                      .get(),
                  builder: (context, userSnapshot) {
                    if (!userSnapshot.hasData) {
                      return const SizedBox();
                    }

                    final user = UserModel.fromFirestore(userSnapshot.data!);
                    return _chatTile(
                      context,
                      user: user,
                      lastMessage: lastMessage,
                      lastMessageTime: lastMessageTime,
                      unreadCount: unreadCount,
                      onTap: () {
                        _markAsRead(otherUserId);
                        Get.to(
                          () => ChatScreen(receiver: user),
                          binding: ChatBindings(),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(Icons.forum_outlined,
                  size: 32, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noChats,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _startNewChat(context),
              icon: const Icon(Icons.add_comment_outlined, size: 20),
              label: Text(l10n.newChat),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chatTile(
    BuildContext context, {
    required UserModel user,
    required String lastMessage,
    required DateTime? lastMessageTime,
    required int unreadCount,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cardColor = theme.cardTheme.color ?? scheme.surfaceContainerLowest;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _avatar(context, user),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (lastMessageTime != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            timeago.format(lastMessageTime,
                                locale: Localizations.localeOf(context)
                                    .languageCode),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: unreadCount > 0
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (unreadCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              unreadCount.toString(),
                              style: theme.textTheme.labelMedium
                                  ?.copyWith(color: scheme.onPrimary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
