import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/edit_catogary_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/edit_catogary_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/get_catogary_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/get_catogary_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Model/catogary_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class EditCatodry extends StatelessWidget {
  const EditCatodry({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController name = TextEditingController();
    Category? selectedCategory;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CategoryCubit()..fetchCategories()),
        BlocProvider(create: (_) => EditCatogaryCubit()),
      ],
      child: BlocBuilder<EditCatogaryCubit, EditCatogaryState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.pagebackground,
            appBar: AppBar(
              backgroundColor: AppColors.pagebackground,
              centerTitle: true,
              title: AuthText(
                text: 'تعديل القسم',
                size: 30,
                color: AppColors.backgroundColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            body: BlocListener<EditCatogaryCubit, EditCatogaryState>(
              listener: (context, state) {
                if (state is EditCatogaryLoading) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("⏳ جاري تعديل القسم...")),
                  );
                } else if (state is EditCatogarySuccess) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("✅ ${'تم التعديل '}")));
                  Navigator.pop(context, true);
                } else if (state is EditCatogaryError) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("❌ ${state.message}")));
                }
              },
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                children: [
                  SizedBox(height: 200.h),
                  BlocBuilder<CategoryCubit, CategoryState>(
                    builder: (context, state) {
                      if (state is CategoryLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is CategorySuccess) {
                        return DropdownButtonFormField2<Category>(
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.red.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: AppColors.amber,
                                width: 2,
                              ),
                            ),
                          ),
                          dropdownStyleData: DropdownStyleData(
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          hint: const Text(
                            'اختر القسم',
                            style: TextStyle(
                              color: AppColors.amber,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          items:
                              state.categories
                                  .map(
                                    (cat) => DropdownMenuItem<Category>(
                                      value: cat,
                                      child: Text(
                                        cat.name,
                                        style: const TextStyle(
                                          color: AppColors.amber,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              selectedCategory = value;
                              context.read<CategoryCubit>().selectCategory(
                                value,
                              );
                            }
                          },
                        );
                      } else if (state is CategoryError) {
                        return Text(
                          "❌ ${state.message}",
                          style: const TextStyle(color: Colors.red),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  SizedBox(height: 20.h),
                  CustomTextField(
                    controller: name,
                    keyboardType: TextInputType.text,
                    borderRadius: 15,
                    fillColor: AppColors.pagebackground,
                    textColor: AppColors.backgroundColor,
                    hint: 'أدخل الاسم الجديد',
                    borderColor: AppColors.amber,
                  ),
                  SizedBox(height: 40.h),
                  OnBordingContainer(
                    width: 150,
                    height: 60,
                    color: AppColors.amber,
                    widget: AuthText(
                      text: 'تعديل',
                      size: 20,
                      color: AppColors.pagebackground,
                      fontWeight: FontWeight.w500,
                    ),
                    onTap: () {
                      if (selectedCategory == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("⚠️ اختر القسم أولاً")),
                        );
                        return;
                      }
                      if (name.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("⚠️ أدخل الاسم الجديد")),
                        );
                        return;
                      }

                      context.read<EditCatogaryCubit>().editCatogary(
                        id: selectedCategory!.id,
                        newName: name.text,
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
