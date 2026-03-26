import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Auth/ForgetPassword/Cubit/forget_password_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/ForgetPassword/Pages/ForgetPassword.dart';
import 'package:supermarkit/presentation/Pages/Auth/Login/Cubit/login_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/Register/Cubit/register_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/Register/Pages/Register.dart';
import 'package:supermarkit/presentation/Pages/Home/NavigationBarWidged/navigationBarWidget.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Login extends StatelessWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController email = TextEditingController();
    TextEditingController password = TextEditingController();
    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginLoding) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is LoginSuccessful) {
          Navigator.of(context).pop();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (context) => NavigationBarwidget(
                    token: state.token,
                    // userId: state.userId,
                  ),
            ),
          );
        } else if (state is LoginField) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.massage), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'تسجيل الدخول',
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
              controller: email,
              keyboardType: TextInputType.emailAddress,
              borderRadius: 15,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              prefixIcon: Icon(Icons.email_outlined),
              hint: 'أدخل بريدك الإلكتروني',
              borderColor: AppColors.primaryColors,
            ),
            SizedBox(height: 5.h),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => BlocProvider.value(
                            value: ForgetPasswordCubit(),
                            child: ForgetPassword(),
                          ),
                    ),
                  );
                },
                child: AuthText(
                  text: 'هل نسيت كلمة المرور؟',
                  size: 15,
                  color: AppColors.primaryColors,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: 5.h),
            CustomTextField(
              controller: password,
              keyboardType: TextInputType.emailAddress,
              borderRadius: 15,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              prefixIcon: Icon(Icons.lock_outlined),
              hint: 'أدخل كلمة المرور',
              borderColor: AppColors.primaryColors,
              toggleObscure: true,
              obscureText: true,
            ),
            SizedBox(height: 50.h),
            OnBordingContainer(
              width: 200,
              height: 50,
              color: AppColors.primaryColors,
              widget: AuthText(
                text: 'تسجيل الدخول',
                size: 20,
                color: AppColors.pagebackground,
                fontWeight: FontWeight.w700,
              ),
              onTap: () async {
                if (email.text.isEmpty || password.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(' رجاءً قم بملء جميع الحقول'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                await BlocProvider.of<LoginCubit>(
                  context,
                ).login(email: email.text, password: password.text);
              },
            ),
            SizedBox(height: 30.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => BlocProvider.value(
                              value: RegisterCubit(),
                              child: Register(),
                            ),
                      ),
                    );
                  },
                  child: AuthText(
                    text: 'سجّل الآن',
                    size: 20,
                    color: AppColors.primaryColors,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AuthText(
                  text: ' ليس لديك حساب؟ ',
                  size: 20,
                  color: AppColors.backgroundColor,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
