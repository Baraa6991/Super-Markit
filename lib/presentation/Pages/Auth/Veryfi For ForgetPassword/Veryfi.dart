import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart' show AppColors;
import 'package:supermarkit/presentation/Pages/Auth/Reset%20Password/resetPassword/reset_password_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/Reset%20Password/pages/resetPassword.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Veryfi extends StatelessWidget {
  final String email;
  const Veryfi({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    TextEditingController otpController = TextEditingController();
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'التأكيد',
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
          PinCodeTextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            appContext: context,
            length: 6,
            obscureText: false,
            animationType: AnimationType.fade,
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              borderRadius: BorderRadius.circular(10),
              fieldHeight: 50,
              fieldWidth: 40,
              activeFillColor: AppColors.pagebackground,
              selectedColor: AppColors.primaryColors,
              selectedFillColor: AppColors.pagebackground,
              inactiveColor: AppColors.backgroundColor,
              inactiveFillColor: AppColors.pagebackground,
              activeColor: AppColors.primaryColors,
            ),
            backgroundColor: AppColors.pagebackground,
            textStyle: TextStyle(color: AppColors.backgroundColor),
            enableActiveFill: true,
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
            onTap: () {
             int otp = int.tryParse(otpController.text) ?? 0;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: ResetPasswordCubit(),
                          child: Resetpassword(
                            email: email,
                            otp: otp,
                          ),
                        ),
                      ),
                    );
            },
          ),
        ],
      ),
    );
  }
}
