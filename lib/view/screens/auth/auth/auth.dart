import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/auth/auth_controller.dart';
import 'package:tuncbt/view/screens/auth/auth/forget_pass.dart';
import 'package:tuncbt/view/widgets/modern_card_widget.dart';
import 'package:tuncbt/view/widgets/glassmorphic_button.dart';

class AuthScreen extends GetView<AuthController> {
  static const routeName = "/auth";
  final bool isLogin;
  AuthScreen({super.key, this.isLogin = true});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildScrollableContent(context),
    );
  }

  Widget _buildScrollableContent(BuildContext context) {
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
                SizedBox(height: isLargeTablet ? 100.0 : 60.h),
                _buildTitle(context),
                SizedBox(height: isLargeTablet ? 24.0 : 16.h),
                _buildToggleAuthModeText(context),
                SizedBox(height: isLargeTablet ? 60.0 : 40.h),
                ModernInfoCard(
                  child: _buildForm(context),
                ),
                if (isLogin) _buildForgetPasswordButton(context),
                SizedBox(height: isLargeTablet ? 32.0 : 24.h),
                _buildSubmitButton(context),
                SizedBox(height: isLargeTablet ? 60.0 : 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      isLogin ? 'Login' : 'Sign Up',
      style: Theme.of(context).textTheme.headlineMedium,
    );
  }

  Widget _buildToggleAuthModeText(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeTablet = screenWidth >= 1200;
    final fontSize = isLargeTablet ? 20.0 : 16.sp;

    return GestureDetector(
      onTap: () => Get.off(() => AuthScreen(isLogin: !isLogin)),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: fontSize),
          children: [
            TextSpan(
              text: isLogin
                  ? 'Don\'t have an account? '
                  : 'Already have an account? ',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            TextSpan(
              text: isLogin ? 'Sign Up' : 'Login',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeTablet = screenWidth >= 1200;
    final spacing = isLargeTablet ? 24.0 : 16.h;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          if (!isLogin) _buildFullNameField(context),
          SizedBox(height: spacing),
          _buildEmailField(context),
          SizedBox(height: spacing),
          _buildPasswordField(context),
          if (!isLogin) ...[
            SizedBox(height: spacing),
            _buildPhoneNumberField(context),
            SizedBox(height: spacing),
            _buildPositionField(context),
          ],
        ],
      ),
    );
  }

  Widget _buildFullNameField(BuildContext context) {
    return TextFormField(
      controller: controller.fullNameController,
      validator: (value) => value!.isEmpty ? "This Field is missing" : null,
      decoration: _inputDecoration('Full name'),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    return TextFormField(
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      validator: (value) => value!.isEmpty || !value.contains("@")
          ? "Please enter a valid Email address"
          : null,
      decoration: _inputDecoration('Email'),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    return Obx(() => TextFormField(
          controller: controller.passwordController,
          obscureText: controller.obscureText.value,
          validator: (value) => value!.isEmpty || value.length < 7
              ? "Please enter a valid password"
              : null,
          decoration: _inputDecoration(
            'Password',
            suffixIcon: IconButton(
              icon: Icon(
                controller.obscureText.value
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              onPressed: controller.toggleObscureText,
            ),
          ),
        ));
  }

  Widget _buildPhoneNumberField(BuildContext context) {
    return TextFormField(
      controller: controller.phoneNumberController,
      keyboardType: TextInputType.phone,
      validator: (value) =>
          value!.isEmpty ? AppLocalizations.of(context)!.fieldRequired : null,
      decoration:
          _inputDecoration(AppLocalizations.of(context)!.registerPhone),
    );
  }

  Widget _buildPositionField(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.showJobCategoriesDialog(),
      child: AbsorbPointer(
        child: TextFormField(
          controller: controller.positionCPController,
          validator: (value) => value!.isEmpty
              ? AppLocalizations.of(context)!.fieldRequired
              : null,
          decoration:
              _inputDecoration(AppLocalizations.of(context)!.registerPosition),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: hint,
      suffixIcon: suffixIcon,
    );
  }

  Widget _buildForgetPasswordButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => Get.to(() => const ForgetPasswordScreen()),
        child: Text(AppLocalizations.of(context)!.loginResetPassword),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeTablet = screenWidth >= 1200;

    return Obx(() => ModernPrimaryButton(
          text: isLogin
              ? AppLocalizations.of(context)!.loginButton
              : AppLocalizations.of(context)!.registerButton,
          icon: Icon(
            isLogin ? Icons.login : Icons.person_add,
            color: scheme.onPrimary,
            size: isLargeTablet ? 28.0 : 20.sp,
          ),
          onPressed: controller.isLoading.value ? null : _submitForm,
          isLoading: controller.isLoading.value,
          fullWidth: true,
        ));
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (isLogin) {
        controller.login();
      } else {
        controller.signUp();
      }
    }
  }
}
