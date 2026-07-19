// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tuncbt/core/models/user_model.dart';
import 'package:tuncbt/view/screens/chat/chat_controller.dart';
import 'package:tuncbt/view/screens/chat/widgets/bottom_chat_field.dart';
import 'package:tuncbt/view/screens/chat/widgets/chat_list.dart';

class ChatScreen extends GetView<ChatController> {
  static String routeName = "/chatScreen";
  final UserModel receiver;

  const ChatScreen({
    super.key,
    required this.receiver,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize controller with receiver data
    final chatController = Get.put(ChatController());
    chatController.initializeReceiver(receiver);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(receiver.name),
            // Wrap only the online status in Obx
            Obx(() => Text(
                  chatController.isReceiverOnline.value ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                )),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: receiver.imageUrl.isEmpty
                ? CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      receiver.name.isNotEmpty
                          ? receiver.name[0].toUpperCase()
                          : '?',
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  )
                : CircleAvatar(
                    backgroundImage: NetworkImage(receiver.imageUrl),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ChatList(
              receiverUserId: receiver.id,
              isGroupChat: false,
            ),
          ),
          BottomChatField(
            receiverUserId: receiver.id,
            isGroupChat: false,
          ),
        ],
      ),
    );
  }
}
