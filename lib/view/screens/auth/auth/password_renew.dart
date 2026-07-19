import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tuncbt/view/screens/auth/auth_controller.dart';

class PasswordRenew extends StatefulWidget {
  static const routeName = "/password";
  const PasswordRenew({super.key});

  @override
  State<PasswordRenew> createState() => _PasswordRenewState();
}

class _PasswordRenewState extends State<PasswordRenew> {
  // Screen-local key: controller-held GlobalKeys crash with
  // "Duplicate GlobalKey" when two auth screens share the stack.
  final _formKey = GlobalKey<FormState>();

  AuthController get controller => Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(),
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
                  SizedBox(height: size.width >= 1200 ? 60.0 : 32.h),
                  Text(
                    'Password Reset',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  SizedBox(height: size.width >= 1200 ? 60.0 : 40.h),
                  _buildEmailField(context),
                  SizedBox(height: size.width >= 1200 ? 24.0 : 16.h),
                  FilledButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        controller.resetPassword();
                      }
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Reset Password'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    return TextFormField(
      controller: controller.forgetPassTextController,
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
      decoration: const InputDecoration(
        labelText: 'Email address',
        prefixIcon: Icon(Icons.email_outlined),
      ),
    );
  }
}
