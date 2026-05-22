import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../cubit/auth_cubit.dart';

class ResetPasswordScreen extends StatelessWidget {
  ResetPasswordScreen({super.key});

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthCubit, AppAuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Password updated successfully"),
              ),
            );

            Navigator.pushNamedAndRemoveUntil(
              context,
              '/',
                  (route) => false,
            );
          }

          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<AuthCubit>();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 60.h),

                  AppText(
                    text: "Create New Password 🔑",
                    size: 30,
                    weight: FontWeight.bold,
                  ),

                  SizedBox(height: 12.h),

                  AppText(
                    text: "Enter your new password",
                    size: 15,
                    color: AppColors.grey,
                  ),

                  SizedBox(height: 40.h),

                  AppTextField(
                    hintText: "New Password",
                    controller: passwordController,
                    obscureText: true,
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 20.h),

                  AppTextField(
                    hintText: "Confirm Password",
                    controller: confirmPasswordController,
                    obscureText: true,
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 40.h),

                  AppButton(
                    text: "Update Password",
                    isLoading: state is AuthLoading,
                    onPressed: () {
                      final pass = passwordController.text.trim();
                      final confirm =
                      confirmPasswordController.text.trim();

                      if (pass != confirm) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Passwords do not match"),
                          ),
                        );
                        return;
                      }

                      cubit.updatePass(pass);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}