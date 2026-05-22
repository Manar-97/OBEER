import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../cubit/auth_cubit.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});

  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocConsumer<AuthCubit, AppAuthState>(
        listener: (context, state) {
          if (state is AuthPasswordSent) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Reset password email sent"),
              ),
            );
          }

          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<AuthCubit>();

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 50.h),

                AppText(
                  text: "Forgot Password 🔐",
                  size: 30,
                  weight: FontWeight.bold,
                ),

                SizedBox(height: 12.h),

                AppText(
                  text: "Enter your email to reset password",
                  size: 15,
                  color: AppColors.grey,
                ),

                SizedBox(height: 40.h),

                AppTextField(
                  hintText: "Email Address",
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 40.h),

                AppButton(
                  text: "Send Reset Link",
                  isLoading: state is AuthLoading,
                  onPressed: () {
                    cubit.sendResetPass(
                      emailController.text.trim(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}