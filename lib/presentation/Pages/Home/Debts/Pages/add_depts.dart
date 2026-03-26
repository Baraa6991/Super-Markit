import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/add_debtors_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/add_debtors_state.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class AddDepts extends StatelessWidget {
  AddDepts({super.key});

  final TextEditingController _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddDebtorUICubit(),
      child: BlocConsumer<AddDebtorUICubit, AddDebtorUIState>(
        listener: (context, state) {
          if (state.isSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم إضافة المدين بنجاح!')),
            );
            Navigator.pop(context, true);
          }

          if (state.error.isNotEmpty) {
            String errorMessage = state.error;

            // 🔹 تحويل رسائل الأخطاء للغة العربية حسب النص الشائع
            if (errorMessage.contains('Network')) {
              errorMessage = 'خطأ في الاتصال بالشبكة، تحقق من الإنترنت.';
            } else if (errorMessage.contains('timeout')) {
              errorMessage = 'انتهت مهلة الاتصال بالخادم.';
            } else if (errorMessage.contains('500')) {
              errorMessage = 'خطأ في الخادم، حاول مرة أخرى لاحقًا.';
            } else if (errorMessage.contains('404')) {
              errorMessage = 'العنصر غير موجود.';
            } else if (errorMessage.contains('Failed to add debtor')) {
              errorMessage = 'فشل في إضافة المدين، يرجى المحاولة مرة أخرى.';
            } else if (errorMessage.contains('name')) {
              errorMessage = 'يرجى إدخال اسم المدين بشكل صحيح.';
            } else {
              errorMessage = 'حدث خطأ غير متوقع، يرجى المحاولة لاحقًا.';
            }

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(errorMessage)));
          }

          // 👈 حافظ على نص الـ controller إذا تغير state.name
          if (_nameController.text != state.name) {
            _nameController.text = state.name;
            _nameController.selection = TextSelection.fromPosition(
              TextPosition(offset: _nameController.text.length),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.pagebackground,
            appBar: AppBar(
              backgroundColor: AppColors.pagebackground,
              centerTitle: true,
              title: AuthText(
                text: 'أضافة مدين',
                size: 30,
                color: AppColors.backgroundColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              children: [
                SizedBox(height: 80.h),
                CustomTextField(
                  controller: _nameController,
                  keyboardType: TextInputType.text,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل اسم المدين',
                  borderColor: AppColors.primaryColors,
                  onChanged:
                      (value) =>
                          context.read<AddDebtorUICubit>().updateName(value),
                ),
                SizedBox(height: 20.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: AppColors.primaryColors),
                    color: AppColors.pagebackground,
                  ),
                  child: DropdownButton<int>(
                    value: state.isBlocked,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('لا')),
                      DropdownMenuItem(value: 1, child: Text('نعم')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        context.read<AddDebtorUICubit>().updateIsBlocked(value);
                      }
                    },
                  ),
                ),
                SizedBox(height: 40.h),
                OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.primaryColors,
                  widget:
                      state.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const AuthText(
                            text: 'أضافة',
                            size: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                  onTap:
                      state.isLoading
                          ? null
                          : () => context.read<AddDebtorUICubit>().submit(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
