import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class CardReceiptPayments extends StatelessWidget {
  const CardReceiptPayments({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthText(
                text: 'receipt_payments',
                size: 18,
                color: AppColors.backgroundColor,
                fontWeight: FontWeight.w700,
              ),SizedBox(height: 5),
              AuthText(
                text: 'tareq',
                size: 18,
                color: AppColors.backgroundColor,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
          SizedBox(width: 70),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.edit, color: AppColors.amber),
          ),
          SizedBox(width: 2),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.delete, color: AppColors.red),
          ),
        ],
      ),
    );
  }
}
