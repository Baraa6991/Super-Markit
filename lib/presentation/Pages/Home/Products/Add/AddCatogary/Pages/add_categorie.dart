import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/add_catogary_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/add_catogary_state.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class AddCategorie extends StatelessWidget {
  const AddCategorie({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController name = TextEditingController();

    return BlocProvider(
      create: (_) => AddCatogaryCubit(),
      child: BlocConsumer<AddCatogaryCubit, AddCatogaryState>(
        listener: (context, state) {
          if (state is AddCatogarySuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("✅ تم إضافة القسم بنجاح")),
            );
            name.clear();
          } else if (state is AddCatogaryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("❌ ${state.masseg}")),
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
                text: 'أضافة قسم',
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
                  keyboardType: TextInputType.text,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل اسم القسم',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 40.h),
                OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.primaryColors,
                  widget: state is AddCatogaryLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : AuthText(
                          text: 'أضافة',
                          size: 20,
                          color: AppColors.pagebackground,
                          fontWeight: FontWeight.w500,
                        ),
                  onTap: () {
                    if (name.text.isNotEmpty) {
                      context
                          .read<AddCatogaryCubit>()
                          .AddCatogary(name: name.text.trim());
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("⚠️ الرجاء إدخال الاسم")),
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
