import 'package:tuncbt/core/config/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jiffy/jiffy.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/screens.dart';
import 'package:tuncbt/view/screens/users/users_controller.dart';

/// Member list per DESIGN_SPEC §4 member tile: r20, min-h 68, avatar 44,
/// quick-action chat circle.
class UsersListView extends GetView<UserController> {
  const UsersListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.teamMembers),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Obx(
            () => ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: controller.users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final user = controller.users[index];
                return _MemberTile(user: user);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final dynamic user;

  const _MemberTile({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cardColor =
        theme.cardTheme.color ?? scheme.surfaceContainerLowest;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          Get.toNamed(ProfileScreen.routeName, arguments: user);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _avatar(context),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.position,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'Katılma: ${Jiffy.parse(user.createdAt.toString()).fromNow()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: AppLocalizations.of(context)!.startChat,
                child: InkWell(
                  onTap: () {
                    Get.toNamed('/chat', arguments: user);
                  },
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.forum,
                            size: 17, color: scheme.onPrimaryContainer),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context) {
    final tunc = TuncColors.of(context);
    final colors = tunc.categoryColors;
    final String id = user.id ?? '';
    final String name = user.name ?? '';
    final String imageUrl = user.imageUrl ?? '';
    final fallbackBg = colors[id.hashCode.abs() % colors.length];

    Widget initialAvatar() => Container(
          color: fallbackBg,
          alignment: Alignment.center,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFFDFDFD),
                  fontWeight: FontWeight.w700,
                ),
          ),
        );

    return SizedBox(
      width: 44,
      height: 44,
      child: ClipOval(
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => initialAvatar(),
              )
            : initialAvatar(),
      ),
    );
  }
}
