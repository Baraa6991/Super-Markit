import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart' show AppColors;
import 'package:supermarkit/presentation/Pages/Auth/Login/Cubit/login_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/Login/Pages/LogIn.dart';
import 'package:supermarkit/presentation/Pages/Auth/Reset%20Password/resetPassword/reset_password_cubit.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Resetpassword extends StatelessWidget {
  final String email;
  final int otp;
  const Resetpassword({super.key, required this.email, required this.otp});

  @override
  Widget build(BuildContext context) {
    TextEditingController Password = TextEditingController();
    TextEditingController comPassword = TextEditingController();
    return BlocListener<ResetPasswordCubit, ResetPasswordState>(
      listener: (context, state) {
        if (state is ResetPasswordLoding) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is ResetPasswordSuccessful) {
          Navigator.of(context).pop();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) =>
                      BlocProvider.value(value: LoginCubit(), child: Login()),
            ),
          );
        } else if (state is ResetPasswordField) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'إعادة تعيين كلمة المرور',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            SizedBox(height: 80.h),
            Image.asset(
              Images.logo,
              width: double.infinity.w,
              height: 250,
              fit: BoxFit.fitHeight,
            ),
            SizedBox(height: 40.h),
            CustomTextField(
              controller: Password,
              keyboardType: TextInputType.emailAddress,
              borderRadius: 15,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              prefixIcon: Icon(Icons.lock_outlined),
              hint: 'أدخل كلمة مرور جديدة',
              borderColor: AppColors.primaryColors,
            ),
            SizedBox(height: 20.h),
            CustomTextField(
              controller: comPassword,
              keyboardType: TextInputType.emailAddress,
              borderRadius: 15,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              prefixIcon: Icon(Icons.lock_outlined),
              hint: 'تأكيد كلمة المرور',
              borderColor: AppColors.primaryColors,
            ),

            SizedBox(height: 50.h),
            OnBordingContainer(
              width: 200,
              height: 50,
              color: AppColors.primaryColors,
              widget: AuthText(
                text: 'حفظ',
                size: 20,
                color: AppColors.pagebackground,
                fontWeight: FontWeight.w700,
              ),
              onTap: () {
                if (Password.text.isEmpty || comPassword.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('⚠️ رجاءً قم بملء جميع الحقول'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                if (Password.text != comPassword.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('⚠️ كلمتا المرور غير متطابقتين'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                BlocProvider.of<ResetPasswordCubit>(
                  context,
                ).verifyCodeAndResetPassword(
                  email: email,
                  otp: otp,
                  password: Password.text,
                  confirmPassword: comPassword.text,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
