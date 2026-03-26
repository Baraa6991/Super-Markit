import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/edit_debtore_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/edit_debtore_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Model/diptor_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class EditDepts extends StatefulWidget {
  const EditDepts({super.key});

  @override
  State<EditDepts> createState() => _EditDeptsState();
}

class _EditDeptsState extends State<EditDepts> {
  int? selectedId;
  String? selectedName;
  TextEditingController nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditDebtoreCubit(),
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'تعديل المدين',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocListener<EditDebtoreCubit, EditDebtoreState>(
          listener: (context, state) {
            if (state is EditDebtoreSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('تم التعديل ')));
              setState(() {
                selectedId = null;
                selectedName = null;
                nameController.clear();
              });
              context.read<DiptorCubit>().fetchAllDiptor();
              Navigator.pop(context, true);
            } else if (state is EditDebtoreError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          child: BlocBuilder<DiptorCubit, DiptorState>(
            builder: (context, state) {
              if (state is DiptorLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is DiptorSuccess) {
                final debtors = state.debtorsResponse.data.debtors;
                return ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  children: [
                    SizedBox(height: 80.h),
                    DropdownButtonFormField2<Debtor>(
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.yellow.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Colors.yellow,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Colors.yellow,
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Colors.yellow,
                            width: 2,
                          ),
                        ),
                      ),
                      dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(
                          color: Colors.yellow.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      hint: const Text(
                        'اختر المدين',
                        style: TextStyle(
                          color: Colors.yellow,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      items:
                          debtors
                              .map(
                                (debtor) => DropdownMenuItem<Debtor>(
                                  value: debtor,
                                  child: Text(
                                    debtor.name,
                                    style: const TextStyle(
                                      color: Colors.yellow,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      value:
                          selectedId != null
                              ? debtors.firstWhere(
                                (d) => d.id == selectedId,
                                orElse: () => debtors.first,
                              )
                              : null,
                      onChanged: (Debtor? newValue) {
                        if (newValue != null) {
                          setState(() {
                            selectedId = newValue.id;
                            selectedName = newValue.name;
                            nameController.text = newValue.name;
                          });
                        }
                      },
                    ),
                    SizedBox(height: 20.h),
                    CustomTextField(
                      controller: nameController,
                      keyboardType: TextInputType.text,
                      borderRadius: 15,
                      fillColor: AppColors.pagebackground,
                      textColor: AppColors.backgroundColor,
                      hint: 'أدخل الاسم الجديد',
                      borderColor: AppColors.amber,
                    ),
                    SizedBox(height: 40.h),
                    BlocBuilder<EditDebtoreCubit, EditDebtoreState>(
                      builder: (context, state) {
                        return OnBordingContainer(
                          width: 150,
                          height: 60,
                          color: AppColors.amber,
                          widget:
                              state is EditDebtoreLoading
                                  ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                  : AuthText(
                                    text: 'تعديل',
                                    size: 20,
                                    color: AppColors.pagebackground,
                                    fontWeight: FontWeight.w500,
                                  ),
                          onTap:
                              state is EditDebtoreLoading
                                  ? null // تعطيل الزر أثناء التحميل
                                  : () {
                                    if (selectedId != null &&
                                        nameController.text.isNotEmpty) {
                                      context
                                          .read<EditDebtoreCubit>()
                                          .editDebtore(
                                            id: selectedId!,
                                            newName: nameController.text,
                                          );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'اختر المدين وأدخل الاسم الجديد',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                        );
                      },
                    ),
                  ],
                );
              } else {
                return const Center(child: Text("لا يوجد بيانات"));
              }
            },
          ),
        ),
      ),
    );
  }
}
