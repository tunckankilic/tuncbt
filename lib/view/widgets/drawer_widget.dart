import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/core/services/team_service.dart';
import 'package:tuncbt/core/models/team.dart';
import 'package:tuncbt/core/models/user_model.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/auth/auth/login.dart';
import 'package:tuncbt/view/screens/bindings.dart';
import 'package:tuncbt/view/screens/inner_screens/screens/profile.dart';
import 'package:tuncbt/view/screens/inner_screens/screens/team_settings.dart';
import 'package:tuncbt/view/screens/inner_screens/screens/upload_task.dart';
import 'package:tuncbt/view/screens/all_workers/all_workers.dart';
import 'package:tuncbt/view/screens/tasks_screen/screens/tasks_screen.dart';
import 'package:tuncbt/user_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer';
import 'package:tuncbt/core/services/team_controller.dart';
import 'package:tuncbt/view/screens/chat/chat_index.dart';
import 'package:tuncbt/core/services/logout_service.dart';

class DrawerController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TeamService _teamService = TeamService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<Team?> currentTeam = Rx<Team?>(null);
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isAdmin = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserAndTeamData();
  }

  Future<void> loadUserAndTeamData() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user != null) {
        // Kullanıcı verilerini yükle
        final userDoc =
            await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          currentUser.value = UserModel.fromFirestore(userDoc);

          // Takım verilerini yükle
          if (currentUser.value?.teamId != null) {
            final result =
                await _teamService.getTeamInfo(currentUser.value!.teamId!);
            if (result.success) {
              currentTeam.value = result.data;
              isAdmin.value =
                  currentUser.value?.teamRole?.name.toLowerCase() == 'admin';
            }
          }
        }
      }
    } catch (e) {
      log('Error loading user and team data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToTeamTasks() {
    if (currentTeam.value != null) {
      Get.off(() => TasksScreen(), binding: InnerScreenBindings());
    }
  }

  void navigateToProfile() {
    final String uid = _auth.currentUser!.uid;
    Get.off(() => ProfileScreen(userId: uid), binding: InnerScreenBindings());
  }

  void navigateToTeamMembers() {
    if (currentTeam.value != null) {
      Get.off(() => AllWorkersScreen(), binding: AllWorkersBindings());
    }
  }

  void navigateToAddTask() {
    if (currentTeam.value != null) {
      Get.to(() => UploadTaskScreen(), binding: InnerScreenBindings());
    }
  }

  void navigateToTeamSettings() {
    if (currentTeam.value != null && isAdmin.value) {
      Get.to(() => const TeamSettingsScreen(), binding: InnerScreenBindings());
    }
  }

  void shareReferralCode() {
    if (currentTeam.value != null) {
      Get.dialog(
        AlertDialog(
          title: Text(AppLocalizations.of(Get.context!)!.referralCode),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppLocalizations.of(Get.context!)!.inviteMembersHint),
              SizedBox(height: 16.h),
              SelectableText(
                currentTeam.value!.referralCode ?? '',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text(AppLocalizations.of(Get.context!)!.cancel),
            ),
          ],
        ),
      );
    }
  }

  Future<void> logout() async {
    Get.dialog(
      AlertDialog(
        title: Text(AppLocalizations.of(Get.context!)!.logout),
        content: Text(AppLocalizations.of(Get.context!)!.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(AppLocalizations.of(Get.context!)!.cancel),
          ),
          TextButton(
            onPressed: () async {
              await _auth.signOut();
              Get.offAll(() => const UserState());
            },
            child: Text(
              AppLocalizations.of(Get.context!)!.ok,
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Navigation drawer per DESIGN_SPEC §4: team-hub header with referral-code
/// card (the bronze moment), h50 pill nav rows, sign-out footer in error.
class DrawerWidget extends StatelessWidget {
  final bool isLargeTablet;

  const DrawerWidget({
    super.key,
    this.isLargeTablet = false,
  });

  Future<void> _handleSignOut(BuildContext context) async {
    try {
      Navigator.of(context).pop(); // Drawer'ı kapat

      final logoutService = Get.find<LogoutService>();
      await logoutService.logout().whenComplete(() {
        Get.offAll(() => Login());
      });
    } catch (e) {
      debugPrint('Sign out error: $e');
      if (!context.mounted) return;
      Get.snackbar(
        AppLocalizations.of(context)!.error,
        AppLocalizations.of(context)!.logoutError,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamController = Get.find<TeamController>();
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Obx(() {
                // isInitialized also refreshes currentTeam / member count.
                teamController.isInitialized;
                return Column(
                  children: [
                    _teamHeader(context, teamController),
                    const SizedBox(height: 16),
                    _referralCard(context, teamController),
                  ],
                );
              }),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _navRow(
                    context,
                    icon: Icons.task_alt_outlined,
                    activeIcon: Icons.task_alt,
                    label: l10n.tasks,
                    active: Get.currentRoute == TasksScreen.routeName,
                    onTap: () {
                      Get.back();
                      Get.toNamed(TasksScreen.routeName);
                    },
                  ),
                  _navRow(
                    context,
                    icon: Icons.forum_outlined,
                    activeIcon: Icons.forum,
                    label: l10n.messages,
                    active: Get.currentRoute == ChatIndexScreen.routeName,
                    trailing: _unreadBadge(context),
                    onTap: () {
                      Get.back();
                      Get.toNamed(ChatIndexScreen.routeName);
                    },
                  ),
                  _navRow(
                    context,
                    icon: Icons.people_outline,
                    activeIcon: Icons.people,
                    label: l10n.allWorkers,
                    active: Get.currentRoute == AllWorkersScreen.routeName,
                    onTap: () {
                      Get.back();
                      Get.toNamed(AllWorkersScreen.routeName);
                    },
                  ),
                  if (teamController.isAdmin)
                    _navRow(
                      context,
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings,
                      label: l10n.teamSettings,
                      active: Get.currentRoute == '/team-settings',
                      onTap: () {
                        Get.back();
                        Get.toNamed('/team-settings');
                      },
                    ),
                  _navRow(
                    context,
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: l10n.profile,
                    active: Get.currentRoute == '/profile',
                    onTap: () {
                      Get.back();
                      Get.toNamed('/profile');
                    },
                  ),
                ],
              ),
            ),
            Divider(color: scheme.outlineVariant, height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: _signOutRow(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Header: r16 primary square with team initial + name + member count.
  Widget _teamHeader(BuildContext context, TeamController teamController) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final teamName =
        teamController.currentTeam?.teamName ?? l10n.teamTasks;
    final initial = teamName.isNotEmpty ? teamName[0].toUpperCase() : 'T';

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                teamName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              Text(
                l10n.teamMemberCount(teamController.teamMembers.length),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// §4 — referral-code card: tertiaryContainer, mono code, copy + share.
  Widget _referralCard(BuildContext context, TeamController teamController) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final code = teamController.currentTeam?.referralCode ?? '';
    if (code.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.key, size: 20, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.referralCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: scheme.onTertiaryContainer),
                ),
                Text(
                  code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                    fontFamily: 'monospace',
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.copy,
                size: 18, color: scheme.onTertiaryContainer),
            tooltip: l10n.referralCode,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.codeCopied)),
              );
            },
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.share_outlined,
                size: 18, color: scheme.onTertiaryContainer),
            tooltip: l10n.shareReferralCode,
            onPressed: () {
              SharePlus.instance.share(ShareParams(
                text: l10n.shareReferralCodeMessage(code),
                subject: l10n.teamInviteSubject,
              ));
            },
          ),
        ],
      ),
    );
  }

  /// §4 — h50 pill nav row; active = secondaryContainer fill + filled icon.
  Widget _navRow(
    BuildContext context, {
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool active,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? scheme.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(active ? activeIcon : icon, size: 22, color: fg),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(color: fg),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Chat unread count badge — primary pill per spec.
  Widget _unreadBadge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser?.uid)
          .collection('chats')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        int unreadCount = 0;
        for (var doc in snapshot.data!.docs) {
          unreadCount +=
              (doc.data() as Map<String, dynamic>)['unreadCount'] as int? ?? 0;
        }
        if (unreadCount == 0) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            unreadCount.toString(),
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: scheme.onPrimary),
          ),
        );
      },
    );
  }

  Widget _signOutRow(BuildContext context) {
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => _handleSignOut(context),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.logout, size: 22, color: error),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.logout,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(color: error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
