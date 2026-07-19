import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tuncbt/l10n/app_localizations.dart';
import 'package:tuncbt/view/screens/auth/auth_bindings.dart';
import 'package:tuncbt/view/screens/auth/auth_controller.dart';
import 'package:tuncbt/view/screens/auth/auth/password_renew.dart';
import 'package:tuncbt/view/screens/auth/auth/register.dart';

class Login extends StatefulWidget {
  static const routeName = "/login";
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // Screen-local key: controller-held GlobalKeys crash with
  // "Duplicate GlobalKey" when two auth screens share the stack.
  final _formKey = GlobalKey<FormState>();

  AuthController get controller => Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: size.width >= 1200 ? 800.0 : double.infinity,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: size.width >= 1200 ? size.width * 0.2 : 20.r,
            ),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  SizedBox(
                      height: size.width >= 1200 ? 100.0 : size.height * 0.06),
                  // Marka karosu
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'T',
                      style: textTheme.headlineMedium
                          ?.copyWith(color: scheme.onPrimary),
                    ),
                  ),
                  SizedBox(height: size.width >= 1200 ? 32.0 : 24.h),
                  Text(
                    AppLocalizations.of(context)!.appTitle,
                    style: textTheme.headlineMedium,
                  ),
                  SizedBox(height: size.width >= 1200 ? 16.0 : 8.h),
                  Row(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.loginNoAccount,
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () =>
                            Get.to(() => SignUp(), binding: AuthBindings()),
                        child: Text(
                          AppLocalizations.of(context)!.register,
                          style: textTheme.titleSmall?.copyWith(
                            color: scheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.width >= 1200 ? 48.0 : 32.h),
                  _buildEmailField(context),
                  SizedBox(height: size.width >= 1200 ? 24.0 : 16.h),
                  _buildPasswordField(context),
                  SizedBox(height: size.width >= 1200 ? 12.0 : 8.h),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Get.toNamed(PasswordRenew.routeName),
                      child: Text(
                          AppLocalizations.of(context)!.loginResetPassword),
                    ),
                  ),
                  SizedBox(height: size.width >= 1200 ? 24.0 : 16.h),
                  Obx(() => FilledButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  controller.login();
                                }
                              },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: controller.isLoading.value
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      scheme.onPrimary),
                                ),
                              )
                            : Text(AppLocalizations.of(context)!.login),
                      )),
                  SizedBox(height: size.width >= 1200 ? 48.0 : 32.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeTablet = screenWidth >= 1200;

    return TextFormField(
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        if (!GetUtils.isEmail(value)) {
          return 'Please enter a valid email';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.loginEmail,
        prefixIcon: Icon(
          Icons.email_outlined,
          size: isLargeTablet ? 28.0 : 24.sp,
        ),
      ),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeTablet = screenWidth >= 1200;

    return TextFormField(
      controller: controller.passwordController,
      obscureText: true,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.loginPassword,
        prefixIcon: Icon(
          Icons.lock_outline,
          size: isLargeTablet ? 28.0 : 24.sp,
        ),
      ),
    );
  }
}

class GoogleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeTablet = screenWidth >= 1200;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(double.infinity, isLargeTablet ? 64.0 : 50.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Image.asset(
            'assets/google_logo.png',
            height: isLargeTablet ? 32.0 : 24.0,
            width: isLargeTablet ? 32.0 : 24.0,
          ),
          SizedBox(width: isLargeTablet ? 16.0 : 10.0),
          Text(
            'Sign in with Google',
            style: TextStyle(
              fontSize: isLargeTablet ? 20.0 : 16.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
