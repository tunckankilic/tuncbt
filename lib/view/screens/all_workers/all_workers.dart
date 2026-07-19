import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/core/services/team_controller.dart';
import 'package:tuncbt/view/screens/all_workers/all_workers_controller.dart';
import 'package:tuncbt/view/widgets/all_workers_widget.dart';
import 'package:tuncbt/view/widgets/drawer_widget.dart';

/// Member list per DESIGN_SPEC §4 Members: flat app bar (menu, team name),
/// "N MEMBERS" label, member tiles.
class AllWorkersScreen extends GetView<AllWorkersController> {
  static const routeName = "/team-members";

  const AllWorkersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teamController = Get.find<TeamController>();
    if (!teamController.isInitialized) {
      teamController.initializeTeamData();
    }

    if (teamController.teamId == null) {
      final scheme = Theme.of(context).colorScheme;
      Get.back();
      Get.snackbar(
        AppLocalizations.of(context)!.error,
        AppLocalizations.of(context)!.teamDataNotFound,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: scheme.error,
        colorText: scheme.onError,
      );
      return const SizedBox.shrink();
    }

    Get.put(AllWorkersController());
    return Scaffold(
      drawer: DrawerWidget(),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, teamController),
          _buildMemberCountLabel(context, teamController),
          _buildWorkersList(teamController, context),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, TeamController teamController) {
    return SliverAppBar(
      pinned: true,
      title: Obx(() => Text(
            teamController.currentTeam?.teamName ??
                AppLocalizations.of(context)!.teamMembers,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )),
    );
  }

  /// §4 — uppercase count label above the tiles.
  Widget _buildMemberCountLabel(
      BuildContext context, TeamController teamController) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Obx(() => Text(
              AppLocalizations.of(context)!
                  .teamMemberCount(teamController.teamMembers.length)
                  .toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 1.2,
              ),
            )),
      ),
    );
  }

  Widget _buildWorkersList(
      TeamController teamController, BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Obx(() {
      if (controller.isLoading.value) {
        return const SliverFillRemaining(
          child: Center(child: CircularProgressIndicator()),
        );
      } else if (controller.workers.isEmpty) {
        return SliverFillRemaining(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.group_off,
                  size: 64,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.noTeamMembers,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (teamController.isAdmin)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      AppLocalizations.of(context)!.inviteMembersHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      } else {
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (BuildContext context, int index) {
              final worker = controller.workers[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: AllWorkersWidget(
                      userID: worker.id,
                      userName: worker.name,
                      userEmail: worker.email,
                      phoneNumber: worker.phoneNumber,
                      positionInCompany: worker.position,
                      userImageUrl: worker.imageUrl,
                      teamRole: worker.teamRole?.name ?? 'Member',
                    ),
                  ),
                ),
              );
            },
            childCount: controller.workers.length,
          ),
        );
      }
    });
  }
}

class AddWorkerScreen extends StatelessWidget {
  const AddWorkerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.addWorker)),
      body: const Center(child: Text('Add Worker Form')),
    );
  }
}
