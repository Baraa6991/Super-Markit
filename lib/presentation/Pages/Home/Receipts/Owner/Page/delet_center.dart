import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/delet_center_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/delet_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/model/center_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class DeletCenter extends StatelessWidget {
  const DeletCenter({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'حذف المركز',
          size: 30,
          color: AppColors.backgroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => DeleteCenterCubit()),
          BlocProvider(create: (_) => GetCenterCubit()..fetchCenter()),
        ],
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            SizedBox(height: 80.h),

            // اختيار المركز
            BlocBuilder<GetCenterCubit, GetCenterState>(
              builder: (context, state) {
                if (state is CenterLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is CenterSuccess) {
                  return DropdownButtonFormField2<Owner>(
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
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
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
                      'اختر المركز',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    items:
                        state.owner
                            .map(
                              (cat) => DropdownMenuItem<Owner>(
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
                        context.read<GetCenterCubit>().selectCenter(value);
                      }
                    },
                  );
                } else if (state is CenterError) {
                  return Text(
                    "❌ ${state.message}",
                    style: const TextStyle(color: Colors.red),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            SizedBox(height: 40.h),

            // زر الحذف مع دايلوغ التأكيد
            BlocConsumer<DeleteCenterCubit, DeleteCenterState>(
              listener: (context, state) {
                if (state is DeleteCenterSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.message,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context, true); // العودة مع إشارة نجاح الحذف
                  // العودة للواجهة السابقة
                  context.read<GetCenterCubit>().fetchCenter(); // تحديث القائمة
                } else if (state is DeleteCenterError) {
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
                      state is DeleteCenterLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : AuthText(
                            text: 'حذف',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w500,
                          ),
                  onTap: () {
                    final selectedCenter =
                        context.read<GetCenterCubit>().selectedCenter;
                    if (selectedCenter != null) {
                      // عرض دايلوغ التأكيد
                      showDialog(
                        context: context,
                        builder:
                            (_) => AlertDialog(
                              title: const Text('تحذير'),
                              content: const Text(
                                '⚠️ سيتم حذف جميع الفواتير المتعلقة بهذا المركز. هل أنت متأكد؟',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('إلغاء'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context); // اغلاق الدايلوغ
                                    context
                                        .read<DeleteCenterCubit>()
                                        .deleteCenter(id: selectedCenter.id);
                                  },
                                  child: const Text('تأكيد'),
                                ),
                              ],
                            ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '⚠ اختر قسم أولاً',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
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
