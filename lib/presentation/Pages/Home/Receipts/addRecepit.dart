import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Page/add_center.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Pages/add_receipte.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Addrecepit extends StatelessWidget {
  const Addrecepit({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pagebackground,
      appBar: AppBar(
        backgroundColor: AppColors.pagebackground,
        centerTitle: true,
        title: AuthText(
          text: 'اضافة',
          size: 30,
          color: AppColors.backgroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        children: [
          SizedBox(height: 260.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OnBordingContainer(
                width: 150,
                height: 70,
                color: AppColors.primaryColors,
                widget: AuthText(
                  text: 'فاتورة',
                  size: 20,
                  color: AppColors.pagebackground,
                  fontWeight: FontWeight.w500,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddReceipte()),
                  ).then((result) {
                    if (result == true) {
                      Navigator.pop(
                        context,
                        true,
                      );
                    }
                  });
                },
              ),
              OnBordingContainer(
                width: 150,
                height: 70,
                color: AppColors.primaryColors,
                widget: AuthText(
                  text: 'مركز جملة',
                  size: 20,
                  color: AppColors.pagebackground,
                  fontWeight: FontWeight.w500,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddCenter()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
