import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart' show AppColors;
import 'package:supermarkit/presentation/Pages/Auth/ForgetPassword/Cubit/forget_password_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/Veryfi%20For%20ForgetPassword/Veryfi.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class ForgetPassword extends StatelessWidget {
  const ForgetPassword({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController email = TextEditingController();
    return BlocListener<ForgetPasswordCubit, ForgetPasswordState>(
      listener: (context, state) {
        if (state is ForgetPasswordLoding) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) =>
                const Center(child: CircularProgressIndicator()),
          );
        } else if (state is ForgetPasswordSuccessful) {
          Navigator.of(context, rootNavigator: true).pop();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  Veryfi(email: email.text),
            ),
          );
        } else if (state is ForgetPasswordField) {
          Navigator.of(context, rootNavigator: true).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('فشل التحقق من الرمز'),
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
            text: 'نسيان كلمة المرور',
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
              hint: 'أدخل البريد الإلكتروني',
              borderColor: AppColors.primaryColors,
            ),

            SizedBox(height: 50.h),
            OnBordingContainer(
              width: 200,
              height: 50,
              color: AppColors.primaryColors,
              widget: AuthText(
                text: 'التالي',
                size: 20,
                color: AppColors.pagebackground,
                fontWeight: FontWeight.w700,
              ),
              onTap: () async {
                      BlocProvider.of<ForgetPasswordCubit>(context)
                          .forgetPassword(email: email.text);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
