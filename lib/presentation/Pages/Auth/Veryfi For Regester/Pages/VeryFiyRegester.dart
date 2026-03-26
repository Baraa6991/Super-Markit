import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart' show AppColors;
import 'package:supermarkit/presentation/Pages/Auth/Login/Pages/LogIn.dart';
import 'package:supermarkit/presentation/Pages/Auth/Veryfi%20For%20Regester/Cubit/code_ckeck_cubit.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Veryfiyregester extends StatelessWidget {
  final String email;
  const Veryfiyregester({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    TextEditingController otpController = TextEditingController();
    return BlocListener<CodeCkeckCubit, CodeCkeckState>(
      listener: (context, state) {
        if (state is CodeCkeckLoding) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is CodeCkeckSuccessful) {
          Navigator.of(context, rootNavigator: true).pop();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Login()),
          );
        } else if (state is CodeCkeckFaild) {
          Navigator.of(context, rootNavigator: true).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message ?? 'فشل التحقق من الرمز'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is ResendOTPSuccessful) {
          Navigator.of(context, rootNavigator: true).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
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
                BlocProvider.of<CodeCkeckCubit>(
                  context,
                ).checkingCode(email: email, otp: otpController.text);
              },
            ),
            SizedBox(height: 20.h),

           
            TextButton(
              onPressed: () {
                BlocProvider.of<CodeCkeckCubit>(
                  context,
                ).resendOTP(email: email, subject: "email verification");
              },
              child: AuthText(
                text: 'إعادة إرسال الرمز',
                size: 18,
                color: AppColors.primaryColors,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
