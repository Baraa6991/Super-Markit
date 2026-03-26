import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/delet_classification_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/delet_classification_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/get_classification_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/get_classification_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Model/classification_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class DeletClassification extends StatelessWidget {
  const DeletClassification({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'حذف تصنيف',
          size: 30,
          color: AppColors.backgroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => DeletClassificationCubit()),
          BlocProvider(
            create: (_) => GetClassificationCubit()..fetchClassification(),
          ),
        ],
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            SizedBox(height: 80.h),

            /// 🔹 قائمة التصنيفات
            BlocBuilder<GetClassificationCubit, GetClassificationState>(
              builder: (context, state) {
                if (state is GetClassificationLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is GetClassificationSuccess) {
                  return DropdownButtonFormField2<Classification>(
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
                      'اختر التصنيف',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    items:
                        state.classifications
                            .map(
                              (cls) => DropdownMenuItem<Classification>(
                                value: cls,
                                child: Text(
                                  cls.name,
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
                        context
                            .read<GetClassificationCubit>()
                            .selectClassification(value);
                      }
                    },
                  );
                } else if (state is GetClassificationError) {
                  return Text(
                    "❌ ${state.message}",
                    style: const TextStyle(color: Colors.red),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            SizedBox(height: 40.h),

            /// 🔹 زر الحذف
            BlocConsumer<DeletClassificationCubit, DeletClassificationState>(
              listener: (context, state) async {
                if (state is DeletClassificationSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.message,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );

                  // 🔄 إعادة تحميل التصنيفات
                  context.read<GetClassificationCubit>().fetchClassification();

                  // 🔙 رجوع إلى الوراء بصفحتين + تحديث الصفحة الرئيسية
                  Navigator.pop(context, true); // نرجع نتيجة النجاح
                } else if (state is DeletClassificationError) {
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
                      state is DeletClassificationLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : AuthText(
                            text: 'حذف',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w500,
                          ),
                  onTap: () {
                    final selected =
                        context
                            .read<GetClassificationCubit>()
                            .selectedClassification;

                    if (selected == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '⚠ اختر تصنيف أولاً',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    // ✅ احفظ الـ context الأصلي قبل فتح الدايلوغ
                    final parentContext = context;

                    // 🔸 اظهار دايلوغ تأكيد قبل الحذف
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text(
                            'تحذير ⚠️',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          content: const Text(
                            'عند حذف التصنيف سيتم أيضًا حذف كمية المنتج الموجودة. هل أنت متأكد من المتابعة؟',
                            style: TextStyle(color: Colors.black87),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context); // إغلاق الدايلوغ فقط
                              },
                              child: const Text('إلغاء'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context); // إغلاق الدايلوغ
                                // ✅ استخدم الـ parentContext بدل context هنا
                                parentContext
                                    .read<DeletClassificationCubit>()
                                    .deleteClassification(id: selected.id);
                              },
                              child: const Text(
                                'تأكيد',
                                style: TextStyle(color: Colors.red),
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
