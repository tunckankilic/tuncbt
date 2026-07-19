import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/inner_screens/inner_screen_controller.dart';
import 'package:tuncbt/core/services/account_deletion.dart';
import 'package:tuncbt/view/widgets/drawer_widget.dart';
import 'package:tuncbt/core/services/team_controller.dart';
import 'package:tuncbt/core/models/user_model.dart';

enum UserType { commenter, worker, currentUser }

class InfoItem {
  final IconData icon;
  final String label;
  final String value;

  InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}

/// Profile per DESIGN_SPEC: flat app bar, r20 flat cards, pill buttons,
/// r28 sheets, destructive actions in error.
class ProfileScreen extends GetView<InnerScreenController> {
  static const routeName = "/profile";
  final String userId;
  final UserType userType;

  const ProfileScreen(
      {super.key, required this.userId, this.userType = UserType.currentUser});

  @override
  Widget build(BuildContext context) {
    final teamController = Get.find<TeamController>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      drawer: DrawerWidget(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return _statusMessage(context, controller.errorMessage.value);
        }

        final user = controller.currentUser.value;
        if (user == UserModel.empty()) {
          return _statusMessage(context, l10n.userNotFound);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProfileHeader(context, user),
                  const SizedBox(height: 24),
                  if (userType == UserType.currentUser) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _showEditProfileModal(context, user),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Profili Düzenle'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _buildInfoCard(
                    context: context,
                    title: l10n.personalInfo,
                    items: [
                      InfoItem(
                        icon: Icons.person_outline,
                        label: l10n.fullName,
                        value: user.name,
                      ),
                      InfoItem(
                        icon: Icons.mail_outline,
                        label: l10n.email,
                        value: user.email,
                      ),
                      InfoItem(
                        icon: Icons.phone_outlined,
                        label: l10n.phoneNumber,
                        value: user.phoneNumber,
                      ),
                      InfoItem(
                        icon: Icons.work_outline,
                        label: l10n.position,
                        value: user.position,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    context: context,
                    title: l10n.teamInfo,
                    items: [
                      InfoItem(
                        icon: Icons.group_outlined,
                        label: l10n.teamName,
                        value: teamController.currentTeam?.teamName ??
                            l10n.teamNotFoundText,
                      ),
                      InfoItem(
                        icon: Icons.shield_outlined,
                        label: l10n.teamRole,
                        value: user.teamRole?.name.capitalize ??
                            l10n.roleNotFoundText,
                      ),
                    ],
                  ),
                  if (userType == UserType.currentUser) ...[
                    const SizedBox(height: 32),
                    _buildDeleteAccountButton(context),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _statusMessage(BuildContext context, String message) {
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
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserModel user) {
    final theme = Theme.of(context);
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundImage: NetworkImage(
            user.imageUrl.isEmpty
                ? 'https://cdn.pixabay.com/photo/2016/08/08/09/17/avatar-1577909_1280.png'
                : user.imageUrl,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user.name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        if (user.position.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            user.position,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required List<InfoItem> items,
    required BuildContext context,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            ...items.map((item) => _buildInfoItem(context, item)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, InfoItem item) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                Icon(item.icon, size: 18, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label, style: theme.textTheme.bodySmall),
                Text(
                  item.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteAccountButton(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: TextButton.icon(
        onPressed: () => _showDeleteAccountDialog(context),
        style: TextButton.styleFrom(foregroundColor: scheme.error),
        icon: const Icon(Icons.delete_forever_outlined, size: 20),
        label: Text(AppLocalizations.of(context)!.deleteAccount),
      ),
    );
  }

  void _showEditProfileModal(BuildContext context, UserModel user) {
    final nameController = TextEditingController(text: user.name);
    final phoneController = TextEditingController(text: user.phoneNumber);
    final positionController = TextEditingController(text: user.position);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Profili Düzenle',
                    style: theme.textTheme.titleLarge,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.fullName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  _showPositionPicker(context, positionController);
                },
                child: AbsorbPointer(
                  child: TextField(
                    controller: positionController,
                    decoration: InputDecoration(
                      labelText: l10n.position,
                      prefixIcon: const Icon(Icons.work_outline),
                      suffixIcon: const Icon(Icons.arrow_drop_down),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) {
                      Get.snackbar('Hata', 'İsim boş olamaz');
                      return;
                    }
                    if (phoneController.text.trim().isEmpty) {
                      Get.snackbar('Hata', 'Telefon numarası boş olamaz');
                      return;
                    }
                    if (positionController.text.trim().isEmpty) {
                      Get.snackbar('Hata', 'Pozisyon boş olamaz');
                      return;
                    }

                    await controller.updateUserProfile(
                      name: nameController.text.trim(),
                      phoneNumber: phoneController.text.trim(),
                      position: positionController.text.trim(),
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  child: Obx(() => controller.isLoading.value
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : const Text('Güncelle')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPositionPicker(
    BuildContext context,
    TextEditingController positionController,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: scheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              AppLocalizations.of(context)!.chooseYourJob,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: Constants.jobsList.length,
              itemBuilder: (context, index) {
                final position = Constants.jobsList[index];
                final selected = positionController.text == position;
                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.work_outline,
                        size: 20, color: scheme.onPrimaryContainer),
                  ),
                  title: Text(position, style: theme.textTheme.bodyLarge),
                  trailing: Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color:
                        selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  onTap: () {
                    positionController.text = position;
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final accountDeletionService = AccountDeletionService();
              await accountDeletionService.deleteAccount(LoginType.email);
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
}
