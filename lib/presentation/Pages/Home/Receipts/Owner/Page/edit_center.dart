import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/edit_center_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/edit_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/model/center_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class EditCenter extends StatelessWidget {
  const EditCenter({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController name = TextEditingController();
    Owner? owner;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GetCenterCubit()..fetchCenter()),
        BlocProvider(create: (_) => EditCenterCubit()),
      ],
      child: BlocBuilder<EditCenterCubit, EditCenterState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.pagebackground,
            appBar: AppBar(
              backgroundColor: AppColors.pagebackground,
              centerTitle: true,
              title: AuthText(
                text: 'تعديل المركز',
                size: 30,
                color: AppColors.backgroundColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            body: BlocListener<EditCenterCubit, EditCenterState>(
              listener: (context, state) async {
                if (state is EditCenterLoading) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("⏳ جاري تعديل القسم...")),
                  );
                } else if (state is EditCenterSuccess) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("✅ ${state.message}")));

                  await context
                      .read<GetCenterCubit>()
                      .fetchCenter(); // ✅ انتظر التحديث
                  Navigator.pop(context, true);
                } else if (state is EditCenterError) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("❌ ${state.message}")));
                }
              },
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                children: [
                  SizedBox(height: 200.h),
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
                            'اختر المركز',
                            style: TextStyle(
                              color: AppColors.amber,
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
                                          color: AppColors.amber,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              owner = value;
                              context.read<GetCenterCubit>().selectCenter(
                                value,
                              );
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
                    widget: BlocBuilder<EditCenterCubit, EditCenterState>(
                      builder: (context, state) {
                        if (state is EditCenterLoading) {
                          return const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          );
                        } else {
                          return AuthText(
                            text: 'تعديل',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w500,
                          );
                        }
                      },
                    ),
                    onTap: () {
                      final cubit = context.read<EditCenterCubit>();

                      if (cubit.state is EditCenterLoading) return;

                      if (owner == null) {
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

                      cubit.editCenter(
                        id: owner!.id,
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
