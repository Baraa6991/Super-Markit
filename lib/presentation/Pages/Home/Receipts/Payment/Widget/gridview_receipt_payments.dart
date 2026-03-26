import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Payment/Widget/card_receipt_payments.dart';

class GridviewReceiptPayments extends StatelessWidget {
  const GridviewReceiptPayments({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.backgroundColor, width: 2),
        borderRadius: BorderRadius.circular(15.r),
      ),
      height: 250.h,
      child: GridView.builder(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        itemCount: 5,
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 400.h,
          childAspectRatio: 5,
          mainAxisSpacing: 2.h,
          crossAxisSpacing: 2.w,
        ),
        itemBuilder: (ctx, index) {
          return CardReceiptPayments();
        },
      ),
    );
  }
}
