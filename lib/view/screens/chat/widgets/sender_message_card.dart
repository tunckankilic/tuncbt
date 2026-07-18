import 'package:flutter/material.dart';
import 'package:swipe_to/swipe_to.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/core/enums/message_enum.dart';
import 'package:tuncbt/view/screens/chat/widgets/display_text_image_gif.dart';

class SenderMessageCard extends StatelessWidget {
  final String message;
  final String date;
  final MessageType type;
  final String? mediaUrl;
  final VoidCallback onRightSwipe;
  final String? replyTo;
  final String? repliedTo;
  final MessageType? repliedMessageType;

  const SenderMessageCard({
    super.key,
    required this.message,
    required this.date,
    required this.type,
    this.mediaUrl,
    required this.onRightSwipe,
    this.replyTo,
    this.repliedTo,
    this.repliedMessageType,
  });

  @override
  Widget build(BuildContext context) {
    final tunc = TuncColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isReplying = replyTo != null && replyTo!.isNotEmpty;

    return SwipeTo(
      onRightSwipe: (details) => onRightSwipe(),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            decoration: BoxDecoration(
              color: tunc.receivedBubble,
              // Anchored corner: bottom-left 6, no tail.
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(6),
              ),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: type == MessageType.text
                      ? const EdgeInsets.only(
                          left: 14, right: 14, top: 10, bottom: 26)
                      : const EdgeInsets.only(
                          left: 6, right: 6, top: 6, bottom: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isReplying) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                tunc.onReceivedBubble.withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                repliedTo ?? 'Reply',
                                style: textTheme.labelMedium
                                    ?.copyWith(color: tunc.onReceivedBubble),
                              ),
                              const SizedBox(height: 2),
                              DisplayTextImageGIF(
                                message: replyTo!,
                                type: repliedMessageType ?? MessageType.text,
                                mediaUrl: mediaUrl,
                                textColor: tunc.onReceivedBubble,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      DisplayTextImageGIF(
                        message: message,
                        type: type,
                        mediaUrl: mediaUrl,
                        textColor: tunc.onReceivedBubble,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 6,
                  right: 12,
                  child: Text(
                    date,
                    style: textTheme.bodySmall?.copyWith(
                      color: tunc.onReceivedBubble.withValues(alpha: .6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
