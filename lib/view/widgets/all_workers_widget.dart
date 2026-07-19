import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tuncbt/core/models/user_model.dart';
import 'package:tuncbt/view/screens/chat/chat_screen.dart';
import 'package:tuncbt/view/screens/inner_screens/inner_screen_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tuncbt/core/config/constants.dart';
import 'package:tuncbt/view/screens/inner_screens/screens/profile.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tuncbt/l10n/app_localizations.dart';

/// Member tile per DESIGN_SPEC §4: r20, min-h 68, avatar 44, role badge
/// (Admin = tertiaryContainer pill, Member = outlined) + quick-action circles.
class AllWorkersWidget extends StatelessWidget {
  final String userID;
  final String userName;
  final String userEmail;
  final String positionInCompany;
  final String phoneNumber;
  final String userImageUrl;
  final String teamRole;
  final bool isLargeTablet;

  const AllWorkersWidget({
    super.key,
    required this.userID,
    required this.userName,
    required this.userEmail,
    required this.positionInCompany,
    required this.phoneNumber,
    required this.userImageUrl,
    required this.teamRole,
    this.isLargeTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: OpenContainer(
        transitionDuration: const Duration(milliseconds: 350),
        openBuilder: (context, _) {
          final controller = Get.put(InnerScreenController());
          controller.loadUserData(userID);

          return ProfileScreen(
            userId: userID,
            userType: UserType.worker,
          );
        },
        closedElevation: 0,
        closedShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        closedColor: Theme.of(context).cardTheme.color ??
            Theme.of(context).colorScheme.surfaceContainerLowest,
        closedBuilder: (context, openContainer) => InkWell(
          onTap: openContainer,
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildAvatar(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _roleBadge(context),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              userEmail.isNotEmpty
                                  ? userEmail
                                  : positionInCompany,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildQuickActions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final tunc = TuncColors.of(context);
    final colors = tunc.categoryColors;
    final fallbackBg = colors[userID.hashCode.abs() % colors.length];

    return Hero(
      tag: 'avatar_$userID',
      child: SizedBox(
        width: 44,
        height: 44,
        child: ClipOval(
          child: userImageUrl.isNotEmpty
              ? Image.network(
                  userImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _initialAvatar(context, fallbackBg),
                )
              : _initialAvatar(context, fallbackBg),
        ),
      ),
    );
  }

  Widget _initialAvatar(BuildContext context, Color bg) {
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : '?';
    return Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFFFDFDFD),
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  /// Admin = tertiaryContainer pill + shield (the bronze moment);
  /// everyone else = outlined pill.
  Widget _roleBadge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isAdmin = teamRole.toLowerCase() == 'admin';
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: isAdmin ? scheme.onTertiaryContainer : scheme.onSurfaceVariant,
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isAdmin ? scheme.tertiaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border:
            isAdmin ? null : Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isAdmin) ...[
            Icon(Icons.shield, size: 11, color: scheme.onTertiaryContainer),
            const SizedBox(width: 3),
          ],
          Text(teamRole.capitalize ?? teamRole, style: labelStyle),
        ],
      ),
    );
  }

  /// §4 — quick actions: 36px circles inside 44px hit areas.
  /// chat = primaryContainer/forum · WhatsApp = success 18% tint ·
  /// mail = secondaryContainer/mail.
  Widget _buildQuickActions(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final success = TuncColors.of(context).success;
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _actionCircle(
          context,
          background: scheme.primaryContainer,
          child:
              Icon(Icons.forum, size: 17, color: scheme.onPrimaryContainer),
          tooltip: l10n.startChat,
          onTap: () => _openChat(context),
        ),
        _actionCircle(
          context,
          background: Color.alphaBlend(
              success.withValues(alpha: .18), scheme.surface),
          child: FaIcon(FontAwesomeIcons.whatsapp, size: 17, color: success),
          tooltip: l10n.sendWhatsApp,
          onTap: () => _openWhatsApp(context),
        ),
        _actionCircle(
          context,
          background: scheme.secondaryContainer,
          child:
              Icon(Icons.mail, size: 17, color: scheme.onSecondaryContainer),
          tooltip: l10n.sendEmail,
          onTap: () => _mailTo(context),
        ),
      ],
    );
  }

  Widget _actionCircle(
    BuildContext context, {
    required Color background,
    required Widget child,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration:
                  BoxDecoration(color: background, shape: BoxShape.circle),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }

  void _openChat(BuildContext context) {
    final user = UserModel(
        id: userID,
        name: userName,
        email: userEmail,
        imageUrl: userImageUrl,
        phoneNumber: phoneNumber,
        position: positionInCompany,
        createdAt: DateTime.now());

    Get.toNamed(
      ChatScreen.routeName,
      arguments: user,
    );
  }

  void _openWhatsApp(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    // Telefon numarasından tüm boşlukları ve özel karakterleri kaldır
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Eğer numara + ile başlamıyorsa ve 0 ile başlıyorsa, 0'ı kaldır ve 90 ekle
    final formattedNumber = cleanNumber.startsWith('+')
        ? cleanNumber.substring(1)
        : cleanNumber.startsWith('0')
            ? '90${cleanNumber.substring(1)}'
            : '90$cleanNumber';

    final whatsappUrl = 'https://wa.me/$formattedNumber';

    if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
      await launchUrl(Uri.parse(whatsappUrl),
          mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.whatsAppError),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _mailTo(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final mailUrl = Uri(
      scheme: 'mailto',
      path: userEmail,
      queryParameters: {
        'subject': l10n.emailSubject,
        'body': l10n.emailBody(userName),
      },
    ).toString();

    if (await canLaunchUrl(Uri.parse(mailUrl))) {
      await launchUrl(Uri.parse(mailUrl), mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.emailError),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
