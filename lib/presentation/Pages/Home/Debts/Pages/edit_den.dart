import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/edit_den_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/edit_den_state.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Model/diptor_model.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_cubit.dart';

class EditDen extends StatelessWidget {
  final DebtItem debt;
  final int debtorId;
  const EditDen({super.key, required this.debt, required this.debtorId});

  @override
  Widget build(BuildContext context) {
    final TextEditingController description =
        TextEditingController(text: debt.description);
    final TextEditingController price =
        TextEditingController(text: debt.price.toString());

    // نستخدم MultiBlocProvider حتى نمرر DiptorCubit الأصلي + EditDenCubit الجديد
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(
          value: BlocProvider.of<DiptorCubit>(context), // ✅ نفس الـ Cubit الأصلي
        ),
        BlocProvider(
          create: (_) => EditDenCubit(), // ✅ Cubit جديد للتعديل فقط
        ),
      ],
      child: BlocConsumer<EditDenCubit, EditDenState>(
        listener: (context, state) {
          if (state is EditDenSuccess) {
            // ✅ تحديث بيانات الديون مباشرة بعد التعديل
            context.read<DiptorCubit>().fetchAllDiptor(reset: true);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('تم تعديل الدين')),
            );

            // ✅ العودة مع إشعار النجاح
            Navigator.pop(context, true);
          } else if (state is EditDenError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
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
                text: 'تعديل الدين',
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
                  controller: description,
                  keyboardType: TextInputType.text,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل التفاصيل',
                  borderColor: AppColors.amber,
                ),
                SizedBox(height: 20.h),
                CustomTextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل السعر',
                  borderColor: AppColors.amber,
                ),
                SizedBox(height: 40.h),
                OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.amber,
                  widget: state is EditDenLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : AuthText(
                          text: 'تعديل',
                          size: 20,
                          color: AppColors.pagebackground,
                          fontWeight: FontWeight.w500,
                        ),
                  onTap: state is EditDenLoading
                      ? null
                      : () {
                          final int parsedPrice = int.tryParse(price.text) ?? 0;
                          if (description.text.isEmpty || parsedPrice <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      "الرجاء إدخال جميع البيانات بشكل صحيح")),
                            );
                            return;
                          }

                          context.read<EditDenCubit>().editDen(
                                id: debt.id,
                                debtorId: debtorId,
                                description: description.text,
                                price: parsedPrice,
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
