import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/add_classfifation_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/add_classfifation_state.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class AddClassification extends StatelessWidget {
  const AddClassification({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController name = TextEditingController();
    return BlocProvider(
      create: (context) => AddClassificationCubit(),
      child: BlocConsumer<AddClassificationCubit, AddClassfifationState>(
        listener: (context, state) {
          if (state is AddClassfifcationSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("✅ تم إضافة القسم بنجاح")));
            name.clear();
          } else if (state is AddClassfifcationError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("❌ ${state.masseg}")));
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.pagebackground,
            appBar: AppBar(
              backgroundColor: AppColors.pagebackground,
              centerTitle: true,
              title: AuthText(
                text: 'أضافة تصنيف',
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
                  controller: name,
                  keyboardType: TextInputType.emailAddress,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل اسم التصنيف',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 40.h),
                OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.primaryColors,
                  widget:
                      state is AddClassfifcationLoading
                          ? const CircularProgressIndicator(
                            color: AppColors.pagebackground,
                          )
                          : AuthText(
                            text: 'إضافة',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w500,
                          ),
                  onTap:
                      state is AddClassfifcationLoading
                          ? null
                          : () {
                            if (name.text.isNotEmpty) {
                              context
                                  .read<AddClassificationCubit>()
                                  .AddClassification(name: name.text.trim());
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("⚠️ الرجاء إدخال الاسم"),
                                ),
                              );
                            }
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
