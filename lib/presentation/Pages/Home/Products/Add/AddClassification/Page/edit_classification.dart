import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/edit_Classification_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/edit_classification_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/get_classification_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/get_classification_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Model/classification_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class EditClassification extends StatelessWidget {
  const EditClassification({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController name = TextEditingController();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GetClassificationCubit()..fetchClassification(),
        ),
        BlocProvider(create: (_) => EditClassificationCubit()),
      ],
      child: BlocListener<EditClassificationCubit, EditClassificationState>(
        listener: (context, state) {
          if (state is EditClassificationLoading) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("⏳ جاري تعديل التصنيف...")),
            );
          } else if (state is EditClassificationSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("✅ ${'تم التعديل '}")));
              Navigator.pop(context, true);
          } else if (state is EditClassificationError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("❌ ${state.message}")));
          }
        },
        child: BlocBuilder<EditClassificationCubit, EditClassificationState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: AppColors.pagebackground,
              appBar: AppBar(
                backgroundColor: AppColors.pagebackground,
                centerTitle: true,
                title: AuthText(
                  text: 'تعديل التصنيف',
                  size: 30,
                  color: AppColors.backgroundColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              body: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                children: [
                  SizedBox(height: 200.h),

                  /// BlocBuilder لجلب التصنيفات
                  BlocBuilder<GetClassificationCubit, GetClassificationState>(
                    builder: (context, state) {
                      if (state is GetClassificationLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is GetClassificationSuccess) {
                        return DropdownButtonFormField2<Classification>(
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.pagebackground,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: AppColors.amber,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: AppColors.amber,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: AppColors.amber,
                                width: 2,
                              ),
                            ),
                          ),
                          hint: const Text(
                            'اختر التصنيف',
                            style: TextStyle(color: AppColors.amber),
                          ),
                          items:
                              state.classifications
                                  .map(
                                    (cls) => DropdownMenuItem<Classification>(
                                      value: cls,
                                      child: Text(
                                        cls.name,
                                        style: const TextStyle(
                                          color: AppColors.amber,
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
                          buttonStyleData: const ButtonStyleData(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.all(
                                Radius.circular(15),
                              ),
                              border: Border.fromBorderSide(
                                BorderSide(color: AppColors.amber),
                              ),
                            ),
                          ),
                          dropdownStyleData: DropdownStyleData(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: AppColors.amber),
                              color: AppColors.pagebackground,
                            ),
                          ),
                          iconStyleData: const IconStyleData(
                            icon: Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.amber,
                            ),
                          ),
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

                  SizedBox(height: 20.h),

                  /// TextField لإدخال الاسم الجديد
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

                  /// زر التعديل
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
                      final selected =
                          context
                              .read<GetClassificationCubit>()
                              .selectedClassification;

                      if (selected == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("⚠️ الرجاء اختيار تصنيف أولا"),
                          ),
                        );
                        return;
                      }

                      if (name.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("⚠️ الرجاء إدخال الاسم الجديد"),
                          ),
                        );
                        return;
                      }

                      context
                          .read<EditClassificationCubit>()
                          .editClassification(
                            id: selected.id,
                            newName: name.text.trim(),
                          );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
