import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/add_den_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/add_den_state.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class AddDen extends StatelessWidget {
  final int debtorId;
  const AddDen({super.key, required this.debtorId});

  @override
  Widget build(BuildContext context) {
    TextEditingController description = TextEditingController();
    TextEditingController price = TextEditingController();
    TextEditingController availableUntil = TextEditingController();

    return BlocProvider(
      create: (_) => AddDenCubit(),
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'أضافة دين',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocConsumer<AddDenCubit, AddDenState>(
          listener: (context, state) {
            if (state is AddDenSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم إضافة الدين بنجاح')),
              );
               Navigator.pop(context, true);
            } else if (state is AddDenError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.masseg)));
            }
          },
          builder: (context, state) {
            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              children: [
                SizedBox(height: 40.h),
                CustomTextField(
                  controller: description,
                  keyboardType: TextInputType.text,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل التفاصيل',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 20.h),
                CustomTextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل السعر',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 20.h),
                CustomTextField(
                  controller: availableUntil,
                  keyboardType: TextInputType.emailAddress,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل تاريخ الإنتهاء',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 40.h),
                OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.primaryColors,
                  widget:
                      state is AddDenLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : AuthText(
                            text: 'أضافة',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w500,
                          ),
                  onTap: () {
                    if (description.text.isEmpty ||
                        price.text.isEmpty ||
                        availableUntil.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى تعبئة جميع الحقول')),
                      );
                      return;
                    }

                    int priceValue = int.tryParse(price.text) ?? 0;

                    context.read<AddDenCubit>().addDebt(
                      debtorId: debtorId,
                      price: priceValue,
                      description: description.text,
                      availableUntil: availableUntil.text,
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
