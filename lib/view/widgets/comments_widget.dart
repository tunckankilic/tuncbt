import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tuncbt/core/models/comment_model.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/inner_screens/inner_screen_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Comment per DESIGN_SPEC §6: avatar 30, name + time header,
/// bubble r 4/16/16/16 on surfaceContainerLow.
class CommentWidget extends StatelessWidget {
  final String commentId;
  final String commenterId;
  final String commenterName;
  final String commentBody;
  final String commenterImageUrl;
  final String commenterTeamRole;
  final DateTime commentTime;
  final bool isLargeTablet;

  const CommentWidget({
    super.key,
    required this.commentId,
    required this.commenterId,
    required this.commenterName,
    required this.commentBody,
    required this.commenterImageUrl,
    required this.commenterTeamRole,
    required this.commentTime,
    this.isLargeTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = Get.find<InnerScreenController>();
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isCommentOwner = currentUserId == commenterId;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 15,
          backgroundImage: NetworkImage(
            commenterImageUrl.isEmpty
                ? 'https://cdn.pixabay.com/photo/2016/08/08/09/17/avatar-1577909_1280.png'
                : commenterImageUrl,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      commenterName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getTimeAgo(context, commentTime),
                    style: theme.textTheme.bodySmall,
                  ),
                  const Spacer(),
                  if (isCommentOwner)
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.more_horiz,
                            size: 18, color: scheme.onSurfaceVariant),
                        onSelected: (value) {
                          if (value == 'edit') {
                            controller.startEditingComment(
                              CommentModel(
                                id: commentId,
                                userId: commenterId,
                                name: commenterName,
                                userImageUrl: commenterImageUrl,
                                body: commentBody,
                                time: commentTime,
                                teamRole: commenterTeamRole,
                              ),
                            );
                          } else if (value == 'delete') {
                            _showDeleteDialog(context, controller);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(Icons.edit_outlined, size: 18),
                                const SizedBox(width: 8),
                                Text(AppLocalizations.of(context)!.edit),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline,
                                    size: 18, color: scheme.error),
                                const SizedBox(width: 8),
                                Text(
                                  AppLocalizations.of(context)!.delete,
                                  style: TextStyle(color: scheme.error),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Obx(() {
                if (controller.isEditingComment.value &&
                    controller.editingCommentId.value == commentId) {
                  return _buildEditView(context, controller);
                }
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Text(
                    commentBody,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEditView(
      BuildContext context, InnerScreenController controller) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextField(
          controller: controller.editCommentController,
          maxLines: null,
          decoration: InputDecoration(
            hintText: l10n.writeYourComment,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => controller.cancelEditingComment(),
              child: Text(l10n.cancel),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => controller.updateComment(commentId),
              child: Text(l10n.save),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showDeleteDialog(
      BuildContext context, InnerScreenController controller) async {
    final l10n = AppLocalizations.of(context)!;
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteComment),
        content: Text(l10n.deleteCommentConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.deleteComment(commentId);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(BuildContext context, DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    final l10n = AppLocalizations.of(context)!;
    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return l10n.daysAgo(difference.inDays);
    } else if (difference.inHours > 0) {
      return l10n.hoursAgo(difference.inHours);
    } else if (difference.inMinutes > 0) {
      return l10n.minutesAgo(difference.inMinutes);
    } else {
      return l10n.justNow;
    }
  }
}
