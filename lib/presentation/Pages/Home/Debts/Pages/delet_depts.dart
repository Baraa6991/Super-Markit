import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/delete_Debtore_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Model/diptor_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/delete_debtore_cubit.dart';

class DeletDepts extends StatefulWidget {
  final List<Debtor> debtors;
  const DeletDepts({super.key, required this.debtors});

  @override
  State<DeletDepts> createState() => _DeletDeptsState();
}

class _DeletDeptsState extends State<DeletDepts> {
  int? selectedId;
  String? selectedName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DeleteDebtoreCubit(),
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'حذف مدين',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocListener<DeleteDebtoreCubit, DeleteDebtoreState>(
          listener: (context, state) {
            if (state is DeleteDebtoreSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'تم الحذف ',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 3),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
              
              setState(() {
                selectedId = null;
                selectedName = null;
              });
            } else if (state is DeleteDebtoreError) {
          
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 3),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }
          },
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            children: [
              SizedBox(height: 80.h),
              DropdownButtonFormField2<Debtor>(
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.red.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                ),
                dropdownStyleData: DropdownStyleData(
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                hint: const Text(
                  'اختر المدين',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                items:
                    widget.debtors
                        .map(
                          (debtor) => DropdownMenuItem<Debtor>(
                            value: debtor,
                            child: Text(
                              debtor.name,
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                value:
                    selectedId != null
                        ? widget.debtors.firstWhere(
                          (d) => d.id == selectedId,
                          orElse: () => widget.debtors.first,
                        )
                        : null,
                onChanged: (Debtor? newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedId = newValue.id;
                      selectedName = newValue.name;
                    });
                  }
                },
              ),
              SizedBox(height: 40.h),
              OnBordingContainer(
                width: 150,
                height: 60,
                color: AppColors.red,
                widget: AuthText(
                  text: 'حذف',
                  size: 20,
                  color: AppColors.pagebackground,
                  fontWeight: FontWeight.w500,
                ),
                onTap: () {
                  if (selectedId != null) {
                    showDialog(
                      context: context,
                      builder:
                          (ctx) => AlertDialog(
                            title: const Text("تأكيد الحذف"),
                            content: Text("هل تريد حذف $selectedName نهائياً؟"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("إلغاء"),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.pop(context, true);
                                  context
                                      .read<DeleteDebtoreCubit>()
                                      .deleteDebtore(id: selectedId!)
                                      .then((_) {})
                                      .catchError((error) {
                                       
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'حدث خطأ أثناء الحذف: $error',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                            backgroundColor: Colors.orange,
                                            duration: Duration(seconds: 3),
                                          ),
                                        );
                                      });
                                },
                                child: const Text("تأكيد"),
                              ),
                            ],
                          ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'يرجى اختيار مدين أولاً',
                          style: TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.orange,
                        duration: Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
