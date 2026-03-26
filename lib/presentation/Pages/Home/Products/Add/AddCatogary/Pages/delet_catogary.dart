import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/delet_catogary_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/delet_catogary_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/get_catogary_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/get_catogary_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Model/catogary_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class DeletCatogary extends StatelessWidget {
  const DeletCatogary({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'حذف قسم',
          size: 30,
          color: AppColors.backgroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => DeleteCategoryCubit()),
          BlocProvider(create: (_) => CategoryCubit()..fetchCategories()),
        ],
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            SizedBox(height: 80.h),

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
                          color: Colors.red,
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
                        color: Colors.red,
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
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        context.read<CategoryCubit>().selectCategory(value);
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

            SizedBox(height: 40.h),

            BlocConsumer<DeleteCategoryCubit, DeleteCategoryState>(
              listener: (context, state) async {
                if (state is DeleteCategorySuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم الحذف',
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );

                  // ✅ نعيد جلب الأقسام
                  context.read<CategoryCubit>().fetchCategories();

                  // ✅ نغلق الصفحتين ونرسل نتيجة النجاح
                  Navigator.pop(context, true);
                } else if (state is DeleteCategoryError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.message,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                return OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: Colors.red,
                  widget:
                      state is DeleteCategoryLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : AuthText(
                            text: 'حذف',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w500,
                          ),
                  onTap: () {
                    final selectedCategory =
                        context.read<CategoryCubit>().selectedCategory;

                    if (selectedCategory == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '⚠ اختر قسم أولاً',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    // ✅ خذ نسخة من السياق الخارجي
                    final pageContext = context;

                    // ✅ إظهار Dialog
                    showDialog(
                      context: context,
                      builder: (dialogContext) {
                        return AlertDialog(
                          backgroundColor: AppColors.pagebackground,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          title: const Text(
                            'تحذير ⚠',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          content: const Text(
                            'إذا قمت بحذف هذا القسم، سيتم حذف جميع المنتجات المتعلقة به.\nهل تريد المتابعة؟',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          actionsAlignment: MainAxisAlignment.center,
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text(
                                'إلغاء',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: () {
                                Navigator.pop(dialogContext); // أغلق الـ dialog
                                // ✅ استخدم pageContext الأصلي للوصول إلى cubit
                                pageContext
                                    .read<DeleteCategoryCubit>()
                                    .deleteCategory(id: selectedCategory.id);
                              },
                              child: const Text(
                                'نعم، حذف',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
