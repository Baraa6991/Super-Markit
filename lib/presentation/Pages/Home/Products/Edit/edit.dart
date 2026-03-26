import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddCatogary/Pages/edit_catodry.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddClassification/Page/edit_classification.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Edit extends StatelessWidget {
  const Edit({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'تعديل',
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
                  color: AppColors.amber,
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
                        builder: (context) => const EditCatodry(),
                      ),
                    );

                    // ✅ لو نجح التعديل في EditCatodry نرجع true إلى ProductsPage
                    if (result == true) {
                      Navigator.pop(context, true);
                    }
                  },
                ),
                OnBordingContainer(
                  width: 150,
                  height: 70,
                  color: AppColors.amber,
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
                        builder: (context) => const EditClassification(),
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
