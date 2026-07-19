import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/core/services/team_controller.dart';
import 'package:tuncbt/view/screens/tasks_screen/tasks_screen_controller.dart';
import 'package:tuncbt/view/widgets/drawer_widget.dart';
import 'package:tuncbt/view/widgets/loading_screen.dart';
import 'package:tuncbt/view/widgets/task_widget.dart';
import 'package:tuncbt/view/screens/inner_screens/screens/upload_task.dart';

/// Task feed per DESIGN_SPEC §6: flat h64 app bar with team subtitle,
/// horizontally scrolling filter chips, task cards, extended bronze FAB.
class TasksScreen extends StatefulWidget {
  static const routeName = "/tasks";

  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final TasksScreenController controller;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    controller = Get.put(TasksScreenController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeTeamController();
    });
  }

  Future<void> _initializeTeamController() async {
    if (!mounted) return;

    try {
      debugPrint('TasksScreen: TeamController başlatılıyor...');
      final teamController = Get.find<TeamController>();
      if (!teamController.isInitialized) {
        await teamController.initializeTeamData();
      }
      debugPrint(
          'TasksScreen: TeamController başlatma durumu: ${teamController.isInitialized}');
    } catch (e) {
      debugPrint('TasksScreen Error: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamController = Get.find<TeamController>();

    if (_isInitializing || teamController.isLoading) {
      return LoadingScreen(
        message: AppLocalizations.of(context)!.loadingTeamData,
      );
    }

    if (!teamController.isInitialized || teamController.teamId == null) {
      return _buildNoTeamScreen();
    }

    return Scaffold(
      drawer: DrawerWidget(),
      appBar: _buildAppBar(context, teamController),
      body: Column(
        children: [
          _buildFilterChips(context),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await teamController.initializeTeamData();
              },
              child: _buildTasksList(context, teamController),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(teamController),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, TeamController teamController) {
    final theme = Theme.of(context);
    return AppBar(
      centerTitle: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppLocalizations.of(context)!.tasks),
          Obx(() {
            final teamName = teamController.currentTeam?.teamName ?? '';
            final count = teamController.teamMembers.length;
            final subtitle = teamName.isEmpty
                ? AppLocalizations.of(context)!.teamMemberCount(count)
                : '$teamName · ${AppLocalizations.of(context)!.teamMemberCount(count)}';
            return Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    final categories = Constants.taskCategoryList;

    return SizedBox(
      height: 52,
      child: Obx(() {
        final current = controller.currentFilter.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          children: [
            _filterChip(
              context,
              label: 'All',
              selected: current.isEmpty,
              onTap: () => controller.filterByCategory('All'),
            ),
            for (final category in categories) ...[
              const SizedBox(width: 8),
              _filterChip(
                context,
                label: category,
                selected: current == category,
                category: category,
                onTap: () => controller.filterByCategory(category),
              ),
            ],
          ],
        );
      }),
    );
  }

  /// §4 chips: "All" selected = primary fill; category selected = 18% tint +
  /// category-colored label + border; unselected = outlined.
  Widget _filterChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
    String? category,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final tunc = TuncColors.of(context);

    Color fill = Colors.transparent;
    Color labelColor = scheme.onSurfaceVariant;
    Color borderColor = scheme.outlineVariant;

    if (selected) {
      if (category == null) {
        fill = scheme.primary;
        labelColor = scheme.onPrimary;
        borderColor = Colors.transparent;
      } else {
        final catColor = tunc.categoryColor(category);
        fill = Color.alphaBlend(
            catColor.withValues(alpha: .18), scheme.surface);
        labelColor = catColor;
        borderColor = catColor;
      }
    }

    return Material(
      color: fill,
      shape: StadiumBorder(side: BorderSide(color: borderColor)),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: labelColor),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoTeamScreen() {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: _EmptyState(
            icon: Icons.group_off_outlined,
            title: l10n.noTeamYet,
            body: l10n.tasksRequireTeam,
          ),
        ),
      ),
    );
  }

  Widget _buildTasksList(BuildContext context, TeamController teamController) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final tasks = controller.getFilteredTasks();
      final l10n = AppLocalizations.of(context)!;

      if (tasks.isEmpty) {
        final canAdd = teamController.isAdmin || teamController.isManager;
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 32),
                  child: _EmptyState(
                    icon: Icons.task_alt,
                    title: l10n.noTasks,
                    body: l10n.addTaskHint,
                    action: canAdd
                        ? FilledButton.icon(
                            onPressed: () =>
                                Get.toNamed(UploadTaskScreen.routeName),
                            icon: const Icon(Icons.add),
                            label: Text(l10n.newTask),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
        );
      }

      final teamId = teamController.teamId ?? '';
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final task = tasks[index];
              return TaskWidget(
                key: ValueKey(task['taskId']),
                taskTitle: task['taskTitle'] ?? l10n.noTitle,
                taskDescription: task['taskDescription'] ?? l10n.noDescription,
                taskId: task['taskId'],
                uploadedBy: task['uploadedBy'] ?? '',
                isDone: task['isDone'] ?? false,
                teamId: teamId,
                taskCategory: task['taskCategory'] ?? '',
                deadline:
                    (task['deadlineDateTimeStamp'] as Timestamp?)?.toDate(),
                commentCount: (task['taskComments'] as List?)?.length ?? 0,
              );
            },
          ),
        ),
      );
    });
  }

  Widget _buildFloatingActionButton(TeamController teamController) {
    return Obx(() {
      if (!teamController.isAdmin && !teamController.isManager) {
        return const SizedBox.shrink();
      }

      return FloatingActionButton.extended(
        onPressed: () {
          Get.toNamed(UploadTaskScreen.routeName);
        },
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context)!.newTask),
      );
    });
  }
}

/// §4 empty state: 64px r24 primaryContainer icon tile + title + body + action.
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(icon,
              size: 32, color: theme.colorScheme.onPrimaryContainer),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        if (action != null) ...[
          const SizedBox(height: 24),
          action!,
        ],
      ],
    );
  }
}
