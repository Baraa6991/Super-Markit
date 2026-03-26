import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Model/product_home_model.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Widget/card_product.dart';

class GridviewProducts extends StatelessWidget {
  final List<Product> products;
  const GridviewProducts({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      // القائمة فارغة → عرض رسالة
      return Container(
        height: 200.h, // يمكنك تعديل الارتفاع حسب الحاجة
        alignment: Alignment.center,
        child: Text(
          'لا يوجد بيانات',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.pagebackground, width: 3),
        borderRadius: BorderRadius.circular(15.r),
      ),
      height: 585.h,
      child: GridView.builder(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 400.w,
          childAspectRatio: 1.5.r,
          mainAxisSpacing: 20.h,
          crossAxisSpacing: 20.w,
        ),
        itemBuilder: (ctx, index) {
          return CardProduct(product: products[index]);
        },
      ),
    );
  }
}
