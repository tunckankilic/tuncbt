import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/inner_screens/inner_screen_controller.dart';
import 'package:tuncbt/view/widgets/comments_widget.dart';

/// Task detail per DESIGN_SPEC §6: chips → headlineSmall title → segmented
/// status pill → meta card → description → comments → pill input bar.
class TaskDetailsScreen extends GetView<InnerScreenController> {
  static const routeName = "/task-details";

  final String uploadedBy;
  final String taskID;
  final String teamId;

  TaskDetailsScreen({
    super.key,
    required this.uploadedBy,
    required this.taskID,
    required this.teamId,
  }) {
    Get.put(InnerScreenController());
    controller.getTaskData(taskID);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value.isNotEmpty) {
          return _buildError(context);
        }
        return Column(
          children: [
            Expanded(child: _buildContent(context)),
            _buildCommentBar(context),
          ],
        );
      }),
    );
  }

  Widget _buildError(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(Icons.error_outline,
                  size: 32, color: scheme.onErrorContainer),
            ),
            const SizedBox(height: 16),
            Text(
              controller.errorMessage.value,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final task = controller.currentTask.value;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (task.category.isNotEmpty) _categoryChip(context),
                _dueChip(context),
              ],
            ),
            const SizedBox(height: 16),
            Text(task.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            _statusPill(context),
            const SizedBox(height: 16),
            _metaCard(context),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)!.taskDescription,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(task.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            _commentsList(context),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(BuildContext context) {
    final tunc = TuncColors.of(context);
    final category = controller.currentTask.value.category;
    final catColor = tunc.categoryColor(category);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tunc.categoryChipFill(
            category, Theme.of(context).colorScheme.surface),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: catColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            category,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: catColor),
          ),
        ],
      ),
    );
  }

  Widget _dueChip(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final deadline = controller.currentTask.value.deadline;
    final isOverdue =
        deadline.isBefore(DateTime.now()) && !controller.currentTask.value.isDone;
    final label = DateFormat.yMMMd(
            Localizations.localeOf(context).toLanguageTag())
        .format(deadline);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isOverdue ? scheme.errorContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOverdue ? Icons.event_busy : Icons.schedule,
            size: 14,
            color:
                isOverdue ? scheme.onErrorContainer : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            '${l10n.deadlineDate} $label',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isOverdue
                      ? scheme.onErrorContainer
                      : scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  /// §6 — segmented status pill: surfaceContainerHigh r999 p4 container;
  /// selected segment fills primary (in progress) or success (done).
  Widget _statusPill(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final success = TuncColors.of(context).success;

    return Obx(() {
      final isDone = controller.currentTask.value.isDone;
      final canUpdate = controller.canUpdateTaskStatus.value;

      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            _statusSegment(
              context,
              label: l10n.taskInProgress,
              icon: Icons.timelapse,
              selected: !isDone,
              fill: scheme.primary,
              onFill: scheme.onPrimary,
              onTap: canUpdate && isDone
                  ? () => controller.updateTaskStatus(taskID, false)
                  : null,
            ),
            const SizedBox(width: 4),
            _statusSegment(
              context,
              label: l10n.taskCompleted,
              icon: Icons.check_circle,
              selected: isDone,
              fill: success,
              onFill: scheme.brightness == Brightness.light
                  ? Colors.white
                  : const Color(0xFF0A0F0B),
              onTap: canUpdate && !isDone
                  ? () => controller.updateTaskStatus(taskID, true)
                  : null,
            ),
          ],
        ),
      );
    });
  }

  Widget _statusSegment(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool selected,
    required Color fill,
    required Color onFill,
    VoidCallback? onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? onFill : scheme.onSurfaceVariant;

    return Expanded(
      child: Material(
        color: selected ? fill : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 40,
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// §6 — meta card: surfaceContainerLow r20 with uploader + date rows.
  Widget _metaCard(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final task = controller.currentTask.value;
    final uploader = controller.currentUser.value;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(uploader.imageUrl.isEmpty
                    ? 'https://cdn.pixabay.com/photo/2016/08/08/09/17/avatar-1577909_1280.png'
                    : uploader.imageUrl),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      uploader.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (uploader.position.isNotEmpty)
                      Text(
                        uploader.position,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Text(
                l10n.uploadedBy,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.today, size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Text(l10n.uploadedOn, style: theme.textTheme.bodySmall),
              const Spacer(),
              Text(
                DateFormat.yMMMd(
                        Localizations.localeOf(context).toLanguageTag())
                    .format(task.createdAt),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _commentsList(BuildContext context) {
    return Obx(() {
      final comments = controller.currentTask.value.comments;
      if (comments.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final comment in comments)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CommentWidget(
                commentId: comment.id,
                commenterId: comment.userId,
                commentBody: comment.body,
                commenterImageUrl: comment.userImageUrl,
                commenterName: comment.name,
                commenterTeamRole: comment.teamRole,
                commentTime: comment.time,
                isLargeTablet: false,
              ),
            ),
        ],
      );
    });
  }

  /// §6 — comment input: pill field + 46px primary send circle.
  Widget _buildCommentBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Obx(() {
      if (!controller.canAddComment.value) return const SizedBox.shrink();

      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller.commentController,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.writeYourComment,
                    counterText: '',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(24)),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(24)),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(24)),
                      borderSide:
                          BorderSide(color: scheme.primary, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: scheme.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => controller.addComment(taskID),
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(Icons.send_rounded,
                        size: 20, color: scheme.onPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
