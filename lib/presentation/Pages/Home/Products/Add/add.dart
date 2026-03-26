import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Pages/add_categorie.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Page/add_classification.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/add_product_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Page/add_products.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Add extends StatelessWidget {
  const Add({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'إضافة',
          size: 30,
          color: AppColors.backgroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        children: [
          SizedBox(height: 200.h),
          Center(
            child: Column(
              children: [
                  OnBordingContainer(
                    width: 150,
                    height: 70,
                    color: AppColors.primaryColors,
                    widget: AuthText(
                      text: 'منتج ',
                      size: 20,
                      color: AppColors.pagebackground,
                      fontWeight: FontWeight.w500,
                    ),
                    onTap: () {
                      Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => BlocProvider.value(
                            value: AddProductCubit(),
                            child: AddProducts(),
                          ),
                    ),
                  );
                    },
                  ),
                SizedBox(height: 40.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OnBordingContainer(
                      width: 150,
                      height: 70,
                      color: AppColors.primaryColors,
                      widget: AuthText(
                        text: 'قسم',
                        size: 20,
                        color: AppColors.pagebackground,
                        fontWeight: FontWeight.w500,
                      ),
                        onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AddCategorie()),
                      );
                    },
                    ),
                    OnBordingContainer(
                      width: 150,
                      height: 70,
                      color: AppColors.primaryColors,
                      widget: AuthText(
                        text: 'تصنيف',
                        size: 20,
                        color: AppColors.pagebackground,
                        fontWeight: FontWeight.w500,
                      ),
                         onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AddClassification()),
                      );
                    },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
