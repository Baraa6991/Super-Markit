import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/edit_product_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Page/edit_product.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Cubit/product_home_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Model/product_home_model.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Cubit/delet_product_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Cubit/delet_product_state.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class CardProduct extends StatelessWidget {
  final Product product;
  const CardProduct({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;
    return BlocProvider(
      create: (_) => DeletProductCubit(),
      child: Builder(
        builder: (context) {
          return Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primaryColors, width: 3),
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: OnBordingContainer(
              color: AppColors.pagebackground,
              width: double.infinity.w,
              height: double.infinity.h,
              widget: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.6.h),
                child: Column(
                  children: [
                    Row(
                      children: [
                        product.image != null
                            ? Image.network(
                              product.image!,
                              height: 90.h,
                              width: 90.w,
                              fit: BoxFit.cover,
                            )
                            : Image.asset(
                              Images.logo,
                              height: 90.h,
                              width: 90.w,
                              fit: BoxFit.cover,
                            ),
                        SizedBox(width: 20.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AuthText(
                              text: 'اسم المنتج : ${product.name}',
                              size: 14,
                              color: AppColors.colorsFavorite,
                              fontWeight: FontWeight.w700,
                            ),
                            SizedBox(height: 3.h),
                            AuthText(
                              text:
                                  'السعر القديم : ${product.oldPrice.toDouble()}',
                              size: 14,
                              color: AppColors.colorsFavorite,
                              fontWeight: FontWeight.w500,
                              textDecoration: TextDecoration.lineThrough,
                            ),
                            SizedBox(height: 3.h),
                            AuthText(
                              text:
                                  'السعر الجديد : ${product.currentPrice.toDouble()}',
                              size: 14,
                              color: AppColors.colorsFavorite,
                              fontWeight: FontWeight.w700,
                            ),
                            SizedBox(height: 3.h),
                            AuthText(
                              text: 'القسم : ${product.categoryName}',
                              size: 14,
                              color: AppColors.colorsFavorite,
                              fontWeight: FontWeight.w700,
                            ),
                            SizedBox(height: 3.h),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children:
                                  product.amounts.map((amount) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AuthText(
                                          text:
                                              'التصنيف : ${amount.classification.name}',
                                          size: 14,
                                          color: AppColors.colorsFavorite,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        SizedBox(height: 3.h),
                                        AuthText(
                                          text: 'الكمية : ${amount.quantity}',
                                          size: 14,
                                          color: AppColors.colorsFavorite,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        SizedBox(height: 10.h),
                                      ],
                                    );
                                  }).toList(),
                            ),
                          ],
                        ),
                        SizedBox(width: 20.w),
                        Column(
                          children: [
                            OnBordingContainer(
                              width: 50,
                              height: 50,
                              color: AppColors.primaryColors,
                              widget: AuthText(
                                text: 'تعديل',
                                size: 15,
                                color: AppColors.pagebackground,
                                fontWeight: FontWeight.w500,
                              ),
                              onTap: () async {
                                final productHomeCubit =
                                    context.read<ProductHomeCubit>();

                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => BlocProvider(
                                          create: (_) => EditProductCubit(),
                                          child: EditProduct(
                                            product: product,
                                            productId: product.id,
                                          ),
                                        ),
                                  ),
                                );

                                if (result == true) {
                                  productHomeCubit.fetchAllProducts(
                                    reset: true,
                                  );
                                }
                              },
                            ),
                            SizedBox(height: 5.h),
                            if (role == "admin")
                              BlocConsumer<
                                DeletProductCubit,
                                DeletProductState
                              >(
                                listener: (context, state) {
                                  final productHomeCubit = context.read<ProductHomeCubit>();
                                  if (state is DeletProductSuccess) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          state.message,
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    productHomeCubit.fetchAllProducts(reset: true);
                                  } else if (state is DeletProductError) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          state.message,
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                builder: (context, state) {
                                  final cubitContext = context;

                                  return OnBordingContainer(
                                    width: 50,
                                    height: 50,
                                    color: AppColors.primaryColors,
                                    widget:
                                        state is DeletProductLoading
                                            ? const CircularProgressIndicator(
                                              color: Colors.white,
                                            )
                                            : AuthText(
                                              text: 'حذف',
                                              size: 15,
                                              color: AppColors.pagebackground,
                                              fontWeight: FontWeight.w500,
                                            ),
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder:
                                            (_) => AlertDialog(
                                              title: const Text('تأكيد الحذف'),
                                              content: Text(
                                                'هل أنت متأكد من حذف المنتج "${product.name}"؟',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                      ),
                                                  child: const Text('إلغاء'),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    cubitContext
                                                        .read<
                                                          DeletProductCubit
                                                        >()
                                                        .deleteProduct(
                                                          id: product.id,
                                                        );
                                                  },
                                                  child: const Text(
                                                    'حذف',
                                                    style: TextStyle(
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                      );
                                    },
                                  );
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
