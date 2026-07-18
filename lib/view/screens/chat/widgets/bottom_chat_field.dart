import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tuncbt/view/screens/chat/chat_controller.dart';
import 'package:tuncbt/view/screens/chat/widgets/message_reply_preview.dart';

class BottomChatField extends GetView<ChatController> {
  final String receiverUserId;
  final bool isGroupChat;

  const BottomChatField({
    super.key,
    required this.receiverUserId,
    required this.isGroupChat,
  });

  void _showAttachmentOptions(BuildContext context) {
    controller.showAttachmentOptions(context, receiverUserId, isGroupChat);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      color: scheme.surface,
      child: Column(
        children: [
          Obx(() => controller.messageReply.value != null
              ? const MessageReplyPreview()
              : const SizedBox()),
          Row(
            children: [
              // Dosya ekleme butonu — 44px daire
              Material(
                color: scheme.surfaceContainerHigh,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _showAttachmentOptions(context),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.attach_file,
                      color: scheme.onSurfaceVariant,
                      size: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Mesaj yazma alanı — pill
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: controller.toggleEmojiKeyboardContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Icon(
                              Icons.emoji_emotions_outlined,
                              color: scheme.onSurfaceVariant,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextFormField(
                          controller: controller.messageController,
                          onChanged: controller.onMessageChanged,
                          style: textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'Mesaj yazın',
                            hintStyle: textTheme.bodyLarge
                                ?.copyWith(color: scheme.onSurfaceVariant),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Gönder butonu — 46px primary daire
              Obx(() {
                final isShowSend = controller.isShowSendButton.value;
                final isSending = controller.isSending.value;
                final enabled = isShowSend && !isSending;

                return Material(
                  color: enabled
                      ? scheme.primary
                      : scheme.onSurface.withValues(alpha: .10),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: enabled
                        ? () => controller.handleSendMessage(
                              context,
                              receiverUserId,
                              isGroupChat,
                            )
                        : null,
                    child: SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(
                        Icons.send_rounded,
                        color: enabled
                            ? scheme.onPrimary
                            : scheme.onSurface.withValues(alpha: .38),
                        size: 22,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          // Emoji klavyesi
          Obx(() => controller.isShowEmojiContainer.value
              ? SizedBox(
                  height: 310,
                  child: EmojiPicker(
                    onEmojiSelected: ((category, emoji) {
                      controller.messageController.text += emoji.emoji;
                      if (!controller.isShowSendButton.value) {
                        controller.isShowSendButton.value = true;
                      }
                    }),
                  ),
                )
              : const SizedBox()),
        ],
      ),
    );
  }
}
