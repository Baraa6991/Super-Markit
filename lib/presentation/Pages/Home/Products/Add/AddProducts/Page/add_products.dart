import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/get_catogary_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Cubit/get_catogary_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Model/catogary_model.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/get_classification_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Cubit/get_classification_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Model/classification_model.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/add_product_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/add_product_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_textFiald.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class AddProducts extends StatelessWidget {
  const AddProducts({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController name = TextEditingController();
    TextEditingController oldPrise = TextEditingController();
    TextEditingController newPrice = TextEditingController();
    TextEditingController quantity = TextEditingController();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AddProductCubit()),
        BlocProvider(create: (context) => CategoryCubit()..fetchCategories()),
        BlocProvider(
          create: (context) => GetClassificationCubit()..fetchClassification(),
        ),
        BlocProvider(create: (context) => ImagePickerCubit()),
      ],
      child: BlocConsumer<AddProductCubit, AddProductState>(
        listener: (context, state) {
          if (state is AddProductSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("✅ تم إضافة المنتج بنجاح")),
            );
            name.clear();
            oldPrise.clear();
            newPrice.clear();
            quantity.clear();
            context.read<ImagePickerCubit>().clearImages();
            int count = 0;
            Navigator.of(context).popUntil((route) {
              return count++ == 2;
            });
          } else if (state is AddProductError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("❌ ${state.masseg}")));
          }
        },
        builder: (context, state) {
          if (state is AddProductLoading) {
            Center(child: CircularProgressIndicator());
          }
          return Scaffold(
            backgroundColor: AppColors.pagebackground,
            appBar: AppBar(
              backgroundColor: AppColors.pagebackground,
              centerTitle: true,
              title: AuthText(
                text: 'إضافة منتج',
                size: 30,
                color: AppColors.backgroundColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              children: [
                SizedBox(height: 80.h),
                ImagePickerField(
                  hint: "أدخل الصورة",
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  borderColor: AppColors.primaryColors,
                  borderitar: AppColors.primaryColors,
                ),
                SizedBox(height: 20.h),
                CustomTextField(
                  controller: name,
                  keyboardType: TextInputType.emailAddress,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل اسم المنتج',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 20.h),
                CustomTextField(
                  controller: oldPrise,
                  keyboardType: TextInputType.number,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل السعر القديم',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 20.h),
                CustomTextField(
                  controller: newPrice,
                  keyboardType: TextInputType.number,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل السعر الجديد',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 20.h),
                CustomTextField(
                  controller: quantity,
                  keyboardType: TextInputType.number,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل الكمية ',
                  borderColor: AppColors.primaryColors,
                ),
                SizedBox(height: 20.h),
                BlocBuilder<CategoryCubit, CategoryState>(
                  builder: (context, state) {
                    if (state is CategoryLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is CategorySuccess) {
                      return DropdownButtonFormField2<Category>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.pagebackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Colors.green),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.green,
                            ), // الإطار الأخضر
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.green,
                              width: 2,
                            ), // عند التركيز
                          ),
                        ),
                        hint: Text(
                          'اختر القسم',
                          style: const TextStyle(color: Colors.green),
                        ),
                        items:
                            state.categories
                                .map(
                                  (cat) => DropdownMenuItem<Category>(
                                    value: cat,
                                    child: Text(
                                      cat.name,
                                      style: const TextStyle(
                                        color: Colors.green,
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

                        buttonStyleData: const ButtonStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                            border: Border.fromBorderSide(
                              BorderSide(color: Colors.green),
                            ),
                          ),
                        ),

                        dropdownStyleData: DropdownStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.green),
                            color: AppColors.pagebackground,
                          ),
                        ),

                        iconStyleData: const IconStyleData(
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Colors.green,
                          ),
                        ),
                      );
                    } else if (state is CategoryError) {
                      return Text("❌ ${state.message}");
                    }
                    return const SizedBox.shrink();
                  },
                ),

                SizedBox(height: 20.h),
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
                            borderSide: const BorderSide(color: Colors.green),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Colors.green),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.green,
                              width: 2,
                            ),
                          ),
                        ),
                        hint: const Text(
                          'اختر التصنيف',
                          style: TextStyle(color: Colors.green),
                        ),
                        items:
                            state.classifications
                                .map(
                                  (cat) => DropdownMenuItem<Classification>(
                                    value: cat,
                                    child: Text(
                                      cat.name,
                                      style: const TextStyle(
                                        color: Colors.green,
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
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                            border: Border.fromBorderSide(
                              BorderSide(color: Colors.green),
                            ),
                          ),
                        ),
                        dropdownStyleData: DropdownStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.green),
                            color: AppColors.pagebackground,
                          ),
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Colors.green,
                          ),
                        ),
                      );
                    } else if (state is GetClassificationError) {
                      return Text("❌ ${state.message}");
                    }
                    return const SizedBox.shrink();
                  },
                ),

                SizedBox(height: 40.h),
                OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.primaryColors,
                  widget:
                      state is AddProductLoading
                          ? const CircularProgressIndicator(
                            color: AppColors.pagebackground,
                          )
                          : AuthText(
                            text: 'إضافة',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w500,
                          ),
                  onTap:
                      state is AddProductLoading
                          ? null // نعطل الزر أثناء التحميل
                          : () {
                            final images =
                                context.read<ImagePickerCubit>().state;
                            final categoryCubit = context.read<CategoryCubit>();
                            final classificationCubit =
                                context.read<GetClassificationCubit>();

                            final selectedCategory =
                                categoryCubit.selectedCategory;
                            final selectedClassification =
                                classificationCubit.selectedClassification;

                            context.read<AddProductCubit>().addProduct(
                              name: name.text,
                              oldPrice: int.tryParse(oldPrise.text) ?? 0,
                              currentPrice: int.tryParse(newPrice.text) ?? 0,
                              quantity: int.tryParse(quantity.text) ?? 0,
                              categoryId: selectedCategory?.id,
                              classificationId: selectedClassification?.id,
                              imagePath:
                                  images.isNotEmpty ? images.first.path : null,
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
