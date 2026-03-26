import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/add_center_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/add_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_cubit.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class AddCenter extends StatelessWidget {
  const AddCenter({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController name = TextEditingController();
    return BlocProvider(
      create: (context) => AddCenterCubit(),
      child: BlocConsumer<AddCenterCubit, AddCenterState>(
        listener: (context, state) {
          if (state is AddCenterSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("✅ تم إضافة القسم بنجاح")));
            name.clear();
            int count = 0;
            Navigator.of(context).popUntil((route) => count++ >= 2);
            context.read<GetCenterCubit>().fetchCenter();
          } else if (state is AddCenterError) {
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
                text: 'أضافة مركز',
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
                  hint: 'أدخل اسم المركز',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 40.h),
                BlocBuilder<AddCenterCubit, AddCenterState>(
                  builder: (context, state) {
                    return OnBordingContainer(
                      width: 150,
                      height: 60,
                      color: AppColors.primaryColors,
                      widget:
                          state is AddCenterLoading
                              ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : AuthText(
                                text: 'أضافة',
                                size: 20,
                                color: AppColors.pagebackground,
                                fontWeight: FontWeight.w500,
                              ),
                      onTap:
                          state is AddCenterLoading
                              ? null
                              : () {
                                if (name.text.isNotEmpty) {
                                  context.read<AddCenterCubit>().AddCenter(
                                    name: name.text.trim(),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("⚠️ الرجاء إدخال الاسم"),
                                    ),
                                  );
                                }
                              },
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
