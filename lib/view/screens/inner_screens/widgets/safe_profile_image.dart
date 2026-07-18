import 'package:tuncbt/core/config/constants.dart';
import 'package:flutter/material.dart';

class SafeProfileImage extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const SafeProfileImage({super.key, this.imageUrl, this.size = 100});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildDefaultAvatar();
    } else {
      return CircleAvatar(
        radius: size / 2,
        backgroundImage: NetworkImage(imageUrl!),
        onBackgroundImageError: (exception, stackTrace) {
          //Error Log
          debugPrint('Error loading image: $exception');
        },
        child:
            imageUrl == null || imageUrl!.isEmpty ? _buildDefaultIcon() : null,
      );
    }
  }

  Widget _buildDefaultAvatar() {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppTheme.surfaceVariantColor,
      child: _buildDefaultIcon(),
    );
  }

  Widget _buildDefaultIcon() {
    return Icon(Icons.person, size: size * 0.6, color: AppTheme.lightTextColor);
  }
}
