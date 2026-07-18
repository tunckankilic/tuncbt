import 'package:flutter/material.dart';
import 'package:swipe_to/swipe_to.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/core/enums/message_enum.dart';
import 'package:tuncbt/view/screens/chat/widgets/display_text_image_gif.dart';

class MyMessageCard extends StatelessWidget {
  final String message;
  final String date;
  final MessageType type;
  final String? mediaUrl;
  final VoidCallback onLeftSwipe;
  final String? replyTo;
  final String? repliedTo;
  final MessageType? repliedMessageType;
  final bool isSeen;

  const MyMessageCard({
    super.key,
    required this.message,
    required this.date,
    required this.type,
    this.mediaUrl,
    required this.onLeftSwipe,
    this.replyTo,
    this.repliedTo,
    this.repliedMessageType,
    required this.isSeen,
  });

  @override
  Widget build(BuildContext context) {
    final tunc = TuncColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isReplying = replyTo != null && replyTo!.isNotEmpty;

    return SwipeTo(
      onLeftSwipe: (details) => onLeftSwipe(),
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  margin: const EdgeInsets.only(left: 15, top: 5, bottom: 5),
                  decoration: BoxDecoration(
                    color: tunc.sentBubble,
                    // Anchored corner: bottom-right 6.
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(6),
                      bottomLeft: Radius.circular(20),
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
                                      tunc.onSentBubble.withValues(alpha: .08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      repliedTo ?? 'Reply',
                                      style: textTheme.labelMedium
                                          ?.copyWith(color: tunc.onSentBubble),
                                    ),
                                    const SizedBox(height: 2),
                                    DisplayTextImageGIF(
                                      message: replyTo!,
                                      type: repliedMessageType ??
                                          MessageType.text,
                                      mediaUrl: mediaUrl,
                                      textColor: tunc.onSentBubble,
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
                              textColor: tunc.onSentBubble,
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 6,
                        right: 12,
                        child: Row(
                          children: [
                            Text(
                              date,
                              style: textTheme.bodySmall
                                  ?.copyWith(color: tunc.sentBubbleTime),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              isSeen ? Icons.done_all : Icons.done,
                              size: 16,
                              color: isSeen
                                  ? tunc.bubbleTail
                                  : tunc.sentBubbleTime,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bronze tail wedge anchored at the bottom-right corner.
              Padding(
                padding: const EdgeInsets.only(bottom: 5, right: 3),
                child: CustomPaint(
                  size: const Size(12, 12),
                  painter: _BubbleTailPainter(color: tunc.bubbleTail),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  final Color color;

  const _BubbleTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BubbleTailPainter oldDelegate) =>
      oldDelegate.color != color;
}
