import 'dart:io';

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
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/edit_product_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/edit_product_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_textFiald.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Model/product_home_model.dart'
    hide Classification;
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class EditProduct extends StatelessWidget {
  final int productId;
  final Product product;
  const EditProduct({
    super.key,
    required this.productId,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    Category? selectedCategory;
    Classification? selectedClassification;

    TextEditingController name = TextEditingController(text: product.name);
    TextEditingController oldPrice = TextEditingController(
      text: product.oldPrice.toString(),
    );
    TextEditingController newPrice = TextEditingController(
      text: product.currentPrice.toString(),
    );
    TextEditingController quantity = TextEditingController(
      text:
          product.amounts.isNotEmpty
              ? product.amounts.first.quantity.toString()
              : "",
    );

    String? selectedImagePath;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CategoryCubit()..fetchCategories()),
        BlocProvider(
          create: (_) => GetClassificationCubit()..fetchClassification(),
        ),
        BlocProvider(create: (_) => ImagePickerCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'تعديل المنتج',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocListener<EditProductCubit, EditProductState>(
          listener: (context, state) {
            if (state is EditProductLoading) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("⏳ جاري التعديل...")),
              );
            } else if (state is EditProductSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("✅ ${'تم التعديل '}")));

              Navigator.pop(context, true);
            } else if (state is EditProductError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("❌ ${state.message}")));
            }
          },
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            children: [
              SizedBox(height: 60.h),
              BlocProvider(
                create: (_) => ImagePickerCubit(),
                child: StatefulBuilder(
                  builder: (context, setState) {
                    return Column(
                      children: [
                        if (selectedImagePath != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(
                              File(selectedImagePath!),
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          )
                        else if (product.image != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.network(
                              product.image!,
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),

                        SizedBox(height: 10),

                        ImagePickerField(
                          hint: 'اختر صورة جديدة',
                          borderRadius: 15,
                          fillColor: AppColors.pagebackground,
                          textColor: AppColors.backgroundColor,
                          borderColor: AppColors.amber,
                          borderitar: AppColors.amber,
                          onImagesSelected: (files) {
                            setState(() {
                              selectedImagePath = files.first.path;
                            });
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),

              SizedBox(height: 20.h),
              CustomTextField(
                controller: name,
                borderRadius: 15,
                fillColor: AppColors.pagebackground,
                textColor: AppColors.backgroundColor,
                hint: 'أدخل الاسم الجديد',
                borderColor: AppColors.amber,
              ),
              SizedBox(height: 20.h),
              CustomTextField(
                controller: oldPrice,
                borderRadius: 15,
                fillColor: AppColors.pagebackground,
                textColor: AppColors.backgroundColor,
                hint: 'أدخل السعر القديم',
                borderColor: AppColors.amber,
                keyboardType: TextInputType.number,
                readOnly: true,
              ),
              SizedBox(height: 20.h),
              CustomTextField(
                controller: newPrice,
                borderRadius: 15,
                fillColor: AppColors.pagebackground,
                textColor: AppColors.backgroundColor,
                hint: 'أدخل السعر الجديد',
                borderColor: AppColors.amber,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 20.h),
              CustomTextField(
                controller: quantity,
                borderRadius: 15,
                fillColor: AppColors.pagebackground,
                textColor: AppColors.backgroundColor,
                hint: 'أدخل الكمية',
                borderColor: AppColors.amber,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 20.h),
              BlocBuilder<CategoryCubit, CategoryState>(
                builder: (context, state) {
                  if (state is CategoryLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is CategorySuccess) {
                    return DropdownButtonFormField2<Category>(
                      value: state.categories.firstWhere(
                        (cat) => cat.name == product.categoryName,
                        orElse: () => state.categories.first,
                      ),

                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.pagebackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: AppColors.amber,
                            width: 2,
                          ),
                        ),
                      ),
                      hint: const Text(
                        'اختر القسم',
                        style: TextStyle(
                          color: AppColors.backgroundColor,
                          fontWeight: FontWeight.w300,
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
                                      color: AppColors.amber,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          selectedCategory = value;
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
              SizedBox(height: 20.h),
              BlocBuilder<GetClassificationCubit, GetClassificationState>(
                builder: (context, state) {
                  if (state is GetClassificationLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is GetClassificationSuccess) {
                    return DropdownButtonFormField2<Classification>(
                      value: state.classifications.firstWhere(
                        (cls) =>
                            product.amounts.isNotEmpty &&
                            cls.id == product.amounts.first.classification.id,
                        orElse: () => state.classifications.first,
                      ),
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.pagebackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: AppColors.amber),
                        ),
                      ),
                      hint: const Text(
                        'اختر التصنيف',
                        style: TextStyle(
                          color: AppColors.backgroundColor,
                          fontWeight: FontWeight.w300,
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
                                      color: AppColors.amber,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          selectedClassification = value;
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
              BlocBuilder<EditProductCubit, EditProductState>(
                builder: (context, state) {
                  return OnBordingContainer(
                    width: 150,
                    height: 60,
                    color: AppColors.amber,
                    widget:
                        state is EditProductLoading
                            ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.pagebackground,
                              ),
                            )
                            : AuthText(
                              text: 'تعديل',
                              size: 20,
                              color: AppColors.pagebackground,
                              fontWeight: FontWeight.w500,
                            ),
                    onTap:
                        state is EditProductLoading
                            ? null // تعطيل الزر أثناء التحميل
                            : () {
                              if (quantity.text.isNotEmpty &&
                                  selectedClassification == null &&
                                  product.amounts.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "⚠️ الرجاء اختيار التصنيف مع الكمية",
                                    ),
                                  ),
                                );
                                return;
                              }

                              context.read<EditProductCubit>().editProduct(
                                id: product.id,
                                name: name.text.isNotEmpty ? name.text : null,
                                oldPrice:
                                    oldPrice.text.isNotEmpty
                                        ? int.tryParse(oldPrice.text)
                                        : null,
                                currentPrice:
                                    newPrice.text.isNotEmpty
                                        ? int.tryParse(newPrice.text)
                                        : null,
                                quantity:
                                    quantity.text.isNotEmpty
                                        ? int.tryParse(quantity.text)
                                        : null,
                                categoryId:
                                    selectedCategory?.id ??
                                    (context.read<CategoryCubit>().state
                                            is CategorySuccess
                                        ? (context.read<CategoryCubit>().state
                                                as CategorySuccess)
                                            .categories
                                            .firstWhere(
                                              (cat) =>
                                                  cat.name ==
                                                  product.categoryName,
                                            )
                                            .id
                                        : null),
                                classificationId:
                                    selectedClassification?.id ??
                                    (product.amounts.isNotEmpty
                                        ? product
                                            .amounts
                                            .first
                                            .classification
                                            .id
                                        : null),
                                quantityClassificationId:
                                    quantity.text.isNotEmpty
                                        ? (selectedClassification?.id ??
                                            product
                                                .amounts
                                                .first
                                                .classification
                                                .id)
                                        : null,
                                imagePath: selectedImagePath,
                              );
                            },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
