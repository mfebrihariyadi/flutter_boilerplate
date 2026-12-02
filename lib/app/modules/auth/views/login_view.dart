import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/components/base_field/enum_base_field.dart';
import '../../../../core/components/base_field/text_input.dart';
import '../../../../core/components/mybutton.dart';
import '../controllers/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: AutofillGroup(
              child: Column(
                children: [
                  TextInputField(
                    controller: controller.usernameController,
                    labelText: 'Username',
                    hintText: 'Username',
                    isLabel: true,
                    autofillHints: const [AutofillHints.username],
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    dismissKeyboardOnTapOutside: true,
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => TextInputField(
                      controller: controller.passwordController,
                      labelText: 'Password',
                      hintText: 'Password',
                      isLabel: true,
                      textType: TextType.password,
                      isHide: controller.isPasswordHidden.value,
                      onPressed: controller.togglePasswordVisibility,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      dismissKeyboardOnTapOutside: true,
                      onFieldSubmitted: (_) => controller.login(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Obx(
                    () => MyButton(
                      label: 'Sign In',
                      loadingLabel: 'Sedang masuk',
                      isLoading: controller.isLoading.value,
                      onPressed: controller.login,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
