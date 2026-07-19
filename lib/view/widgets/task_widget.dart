import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/inner_screens/screens/task_details.dart';
import 'package:tuncbt/core/services/global_methods.dart';
import 'package:tuncbt/core/models/user_model.dart';

/// Task card per DESIGN_SPEC §4: r20, p16, L1 fill.
/// Row1 category chip + due chip · Row2 title · Row3 assignee + comments.
class TaskWidget extends StatelessWidget {
  final String taskTitle;
  final String taskDescription;
  final String taskId;
  final String uploadedBy;
  final bool isDone;
  final String teamId;
  final String taskCategory;
  final DateTime? deadline;
  final int commentCount;

  const TaskWidget({
    super.key,
    required this.taskTitle,
    required this.taskDescription,
    required this.taskId,
    required this.uploadedBy,
    required this.isDone,
    required this.teamId,
    this.taskCategory = '',
    this.deadline,
    this.commentCount = 0,
  });

  // Uploader lookups are cached so list rebuilds don't refire Firestore reads.
  static final Map<String, Future<UserModel?>> _userCache = {};

  Future<UserModel?> _uploaderFuture() {
    if (uploadedBy.isEmpty) return Future.value(null);
    return _userCache.putIfAbsent(uploadedBy, () async {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uploadedBy)
            .get();
        return doc.exists ? UserModel.fromFirestore(doc) : null;
      } catch (_) {
        return null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: Key(taskId),
      background: _buildDismissibleBackground(scheme),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await _showDeleteDialog(context);
      },
      onDismissed: (direction) {
        _deleteTask(context);
      },
      child: _TaskCardBody(
        task: this,
        onTap: () => _navigateToTaskDetails(context),
      ),
    );
  }

  Widget _buildDismissibleBackground(ColorScheme scheme) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }

  void _navigateToTaskDetails(BuildContext context) {
    debugPrint(
        'TaskWidget: Görev detayına yönlendiriliyor - TaskID: $taskId, TeamID: $teamId');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailsScreen(
          taskID: taskId,
          uploadedBy: uploadedBy,
          teamId: teamId,
        ),
      ),
    );
  }

  Future<bool> _showDeleteDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.deleteTask),
            content: Text(l10n.deleteTaskConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError,
                ),
                icon: const Icon(Icons.delete_outline, size: 20),
                label: Text(l10n.delete),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _deleteTask(BuildContext context) async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        GlobalMethod.showErrorDialog(
          error: AppLocalizations.of(context)!.loginRequired,
          context: context,
        );
        return;
      }

      // Kullanıcının takım bilgilerini al
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!context.mounted) return;

      if (!userDoc.exists) {
        GlobalMethod.showErrorDialog(
          error: AppLocalizations.of(context)!.userNotFound,
          context: context,
        );
        return;
      }

      final userData = UserModel.fromFirestore(userDoc);

      // Takım kontrolü
      if (userData.teamId != teamId) {
        GlobalMethod.showErrorDialog(
          error: AppLocalizations.of(context)!.noPermissionToDelete,
          context: context,
        );
        return;
      }

      // Yetki kontrolü
      if (uploadedBy != user.uid &&
          userData.teamRole?.name != 'admin' &&
          userData.teamRole?.name != 'manager') {
        GlobalMethod.showErrorDialog(
          error: AppLocalizations.of(context)!.noPermissionToDelete,
          context: context,
        );
        return;
      }

      // Görevi sil
      await FirebaseFirestore.instance
          .collection('teams')
          .doc(teamId)
          .collection('tasks')
          .doc(taskId)
          .delete();

      if (!context.mounted) return;

      await Fluttertoast.showToast(
        msg: AppLocalizations.of(context)!.taskDeleted,
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: AppTheme.lightTextColor,
        fontSize: 18.0,
      );
    } catch (error) {
      if (!context.mounted) return;
      GlobalMethod.showErrorDialog(
        error: AppLocalizations.of(context)!.taskDeleteError,
        context: context,
      );
    }
  }
}

class _TaskCardBody extends StatelessWidget {
  final TaskWidget task;
  final VoidCallback onTap;

  const _TaskCardBody({required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cardColor = theme.cardTheme.color ?? scheme.surfaceContainerLowest;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Opacity(
            opacity: task.isDone ? 0.72 : 1.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (task.taskCategory.isNotEmpty)
                      Flexible(child: _categoryChip(context, cardColor)),
                    const Spacer(),
                    const SizedBox(width: 8),
                    task.isDone
                        ? _doneChip(context, cardColor)
                        : _dueChip(context),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  task.taskTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: task.isDone ? scheme.onSurfaceVariant : null,
                  ),
                ),
                const SizedBox(height: 12),
                _assigneeRow(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryChip(BuildContext context, Color surface) {
    final tunc = TuncColors.of(context);
    final catColor = tunc.categoryColor(task.taskCategory);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tunc.categoryChipFill(task.taskCategory, surface),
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
          Flexible(
            child: Text(
              task.taskCategory,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: catColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doneChip(BuildContext context, Color surface) {
    final success = TuncColors.of(context).success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Color.alphaBlend(success.withValues(alpha: .15), surface),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 14, color: success),
          const SizedBox(width: 4),
          Text(
            AppLocalizations.of(context)!.taskCompleted,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: success),
          ),
        ],
      ),
    );
  }

  Widget _dueChip(BuildContext context) {
    final deadline = task.deadline;
    if (deadline == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final tunc = TuncColors.of(context);
    final now = DateTime.now();
    final isOverdue = deadline.isBefore(now);
    final isNearDue =
        !isOverdue && deadline.difference(now) < const Duration(hours: 48);
    final label = DateFormat.MMMd(
            Localizations.localeOf(context).toLanguageTag())
        .format(deadline);

    if (isOverdue) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_busy, size: 14, color: scheme.onErrorContainer),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: scheme.onErrorContainer),
            ),
          ],
        ),
      );
    }

    final color = isNearDue ? tunc.warning : scheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style:
              Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }

  Widget _assigneeRow(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: FutureBuilder<UserModel?>(
            future: task._uploaderFuture(),
            builder: (context, snapshot) {
              final user = snapshot.data;
              return Row(
                children: [
                  _avatar(context, user),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      user?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (task.commentCount > 0) ...[
          Icon(Icons.mode_comment_outlined,
              size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            '${task.commentCount}',
            style:
                textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }

  Widget _avatar(BuildContext context, UserModel? user) {
    final tunc = TuncColors.of(context);
    final imageUrl = user?.imageUrl ?? '';
    if (imageUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 12,
        backgroundImage: NetworkImage(imageUrl),
      );
    }
    final colors = tunc.categoryColors;
    final bg = colors[task.uploadedBy.hashCode.abs() % colors.length];
    final initial =
        (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: 12,
      backgroundColor: bg,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: const Color(0xFFFDFDFD),
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
