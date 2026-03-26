import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Auth/Login/Pages/LogIn.dart';
import 'package:supermarkit/presentation/Pages/Auth/Register/Cubit/regester_state.dart';
import 'package:supermarkit/presentation/Pages/Auth/Register/Cubit/register_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/Register/Widget/image.dart';
import 'package:supermarkit/presentation/Pages/Auth/Veryfi%20For%20Regester/Cubit/code_ckeck_cubit.dart';
import 'package:supermarkit/presentation/Pages/Auth/Veryfi%20For%20Regester/Pages/VeryFiyRegester.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Register extends StatelessWidget {
  const Register({super.key});

  @override
  Widget build(BuildContext context) {
    final imagePickerController = Get.put(ImagePickerController());
    TextEditingController firstName = TextEditingController();
    TextEditingController lastName = TextEditingController();
    TextEditingController email = TextEditingController();
    TextEditingController compassword = TextEditingController();
    TextEditingController password = TextEditingController();
    TextEditingController admin = TextEditingController();
    return BlocListener<RegisterCubit, Regesterstate>(
      listener: (context, state) {
        if (state is RegesterLoding) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder:
                (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is RegesterSuccessful) {
          Navigator.of(context).pop();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (context) => BlocProvider.value(
                    value: CodeCkeckCubit(),
                    child: Veryfiyregester(email: email.text),
                  ),
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم التسجيل بنجاح'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is RegesterField) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'إنشاء حساب جديد',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            SizedBox(height: 20.h),
            Image.asset(
              Images.logo,
              width: double.infinity.w,
              height: 150,
              fit: BoxFit.fitHeight,
            ),
            SizedBox(height: 20.h),
            CustomTextField(
              controller: firstName,
              keyboardType: TextInputType.emailAddress,
              borderRadius: 15,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              prefixIcon: Icon(Icons.person_2_outlined),
              hint: 'أدخل الاسم الأول',
              borderColor: AppColors.primaryColors,
            ),
            SizedBox(height: 20.h),
            CustomTextField(
              controller: lastName,
              keyboardType: TextInputType.emailAddress,
              borderRadius: 15,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              prefixIcon: Icon(Icons.person_2_outlined),
              hint: 'أدخل اسم العائلة',
              borderColor: AppColors.primaryColors,
            ),
            SizedBox(height: 20.h),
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
            SizedBox(height: 20.h),
            CustomTextField(
              controller: password,
              hint: 'أدخل كلمة المرور',
              borderColor: AppColors.primaryColors,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              toggleObscure: true,
              obscureText: true,
            ),
            SizedBox(height: 20.h),
            CustomTextField(
              controller: compassword,
              hint: 'أعد إدخال كلمة المرور',
              borderColor: AppColors.primaryColors,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              toggleObscure: true,
              obscureText: true,
            ),
            SizedBox(height: 20.h),
            CustomTextField(
              controller: admin,
              hint: 'كلمة مرور المدير',
              borderColor: AppColors.primaryColors,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              toggleObscure: true,
              obscureText: true,
            ),

            SizedBox(height: 30.h),
            OnBordingContainer(
              width: 200,
              height: 50,
              color: AppColors.primaryColors,
              widget: AuthText(
                text: 'تسجيل',
                size: 20,
                color: AppColors.pagebackground,
                fontWeight: FontWeight.w700,
              ),
              onTap: () async {
                if (firstName.text.isEmpty ||
                    lastName.text.isEmpty ||
                    email.text.isEmpty ||
                    password.text.isEmpty ||
                    compassword.text.isEmpty ||
                    admin.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(' رجاءً قم بملء جميع الحقول'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                if (password.text != compassword.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('كلمتا المرور غير متطابقتين'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                await BlocProvider.of<RegisterCubit>(context).regester(
                  firstName: firstName.text,
                  lastName: lastName.text,
                  email: email.text,
                  passwordConfirmation: compassword.text,
                  password: password.text,
                  app_password: admin.text,
                  image: imagePickerController.selectedImage?.path,
                );
              },
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => Login()),
                    );
                  },
                  child: AuthText(
                    text: 'تسجيل الدخول',
                    size: 20,
                    color: AppColors.primaryColors,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AuthText(
                  text: ' لديك حساب؟',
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
