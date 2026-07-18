import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/auth/auth_controller.dart';

class ForgetPasswordScreen extends GetView<AuthController> {
  static const routeName = "/forgot-pass";

  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeTablet = screenWidth >= 1200;
    final horizontalPadding = isLargeTablet ? screenWidth * 0.2 : 24.w;

    return SafeArea(
      child: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isLargeTablet ? 800.0 : double.infinity,
            ),
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: isLargeTablet ? 60.0 : 32.h),
                _buildTitle(context),
                SizedBox(height: isLargeTablet ? 60.0 : 40.h),
                _buildEmailField(context),
                SizedBox(height: isLargeTablet ? 60.0 : 40.h),
                _buildResetButton(context),
                SizedBox(height: isLargeTablet ? 30.0 : 20.h),
                _buildBackButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.forgotPasswordTitle,
          style: textTheme.headlineMedium,
        ),
        SizedBox(height: 8.h),
        Text(
          AppLocalizations.of(context)!.forgotPasswordSubtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField(BuildContext context) {
    return TextFormField(
      controller: controller.forgetPassTextController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.forgotPasswordEmail,
        prefixIcon: const Icon(Icons.email_outlined),
      ),
    );
  }

  Widget _buildResetButton(BuildContext context) {
    return Obx(() => FilledButton(
          onPressed:
              controller.isLoading.value ? null : controller.resetPassword,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          child: controller.isLoading.value
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.onPrimary),
                  ),
                )
              : Text(AppLocalizations.of(context)!.forgotPasswordReset),
        ));
  }

  Widget _buildBackButton(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => Get.back(),
        child: Text(AppLocalizations.of(context)!.forgotPasswordBackToLogin),
      ),
    );
  }
}
