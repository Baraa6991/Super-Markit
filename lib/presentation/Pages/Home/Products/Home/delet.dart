import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Pages/delet_catogary.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Page/delet_classification.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Delet extends StatelessWidget {
  const Delet({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'حذف',
          size: 30,
          color: AppColors.backgroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        children: [
          SizedBox(height: 260.h),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OnBordingContainer(
                  width: 150,
                  height: 70,
                  color: AppColors.red,
                  widget: AuthText(
                    text: 'قسم',
                    size: 20,
                    color: AppColors.pagebackground,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DeletCatogary(),
                      ),
                    );

                    // ✅ لو تم الحذف بنجاح، نرجع true للصفحة السابقة
                    if (result == true) {
                      Navigator.pop(context, true);
                    }
                  },
                ),
                OnBordingContainer(
                  width: 150,
                  height: 70,
                  color: AppColors.red,
                  widget: AuthText(
                    text: 'تصنيف',
                    size: 20,
                    color: AppColors.pagebackground,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DeletClassification(),
                      ),
                    );

                
                    if (result == true) {
                      Navigator.pop(context, true);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
