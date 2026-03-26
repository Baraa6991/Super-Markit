import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/add.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/delet.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Edit/edit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Cubit/product_home_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Cubit/product_home_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Home/Widget/gridview_products.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class ProductsPage extends StatelessWidget {
  final String token;
  const ProductsPage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;

    return BlocProvider(
      create: (_) => ProductHomeCubit()..fetchAllProducts(reset: true),
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'المنتجات',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocConsumer<ProductHomeCubit, ProductHomeState>(
          listener: (context, state) {
            if (state is ProductHomeError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.masseg),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<ProductHomeCubit>();

            // 🔹 أول تحميل فقط
            if (state is ProductHomeLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // 🔹 عرض البيانات مع الباجينيشن
            if (state is ProductHomePaginationLoading ||
                state is ProductHomeSuccess) {
              final products =
                  state is ProductHomeSuccess
                      ? state.productResponse.data
                      : (state as ProductHomePaginationLoading).products;

              return NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 200 &&
                      cubit.canLoadMore) {
                    cubit.fetchAllProducts();
                  }
                  return false;
                },
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  children: [
                    GridviewProducts(products: products),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => Add()),
                            );
                            cubit.fetchAllProducts(reset: true);
                          },
                          icon: Icon(
                            Icons.add_box_outlined,
                            color: AppColors.primaryColors,
                            size: 50.sp,
                          ),
                        ),
                        if (role == "admin")
                          IconButton(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const Delet(),
                                ),
                              );

                              if (result == true) {
                                context
                                    .read<ProductHomeCubit>()
                                    .fetchAllProducts(reset: true);
                              }
                            },
                            icon: Icon(
                              Icons.disabled_by_default_outlined,
                              color: AppColors.red,
                              size: 50.sp,
                            ),
                          ),
                        IconButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Edit(),
                              ),
                            );

                            if (result == true) {
                              context.read<ProductHomeCubit>().fetchAllProducts(
                                reset: true,
                              );
                            }
                          },
                          icon: Icon(
                            Icons.edit_calendar_outlined,
                            color: AppColors.amber,
                            size: 50.sp,
                          ),
                        ),
                      ],
                    ),

                    // 🔹 لودنغ صغير أثناء الباجينيشن
                    if (cubit.isLoading &&
                        !state.toString().contains("ProductHomeLoading"))
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              );
            }

            // 🔹 حالة الخطأ
            if (state is ProductHomeError) {
              return Center(child: Text(state.masseg));
            }

            // 🔹 لا يوجد بيانات
            return const Center(child: Text("لا يوجد بيانات"));
          },
        ),
      ),
    );
  }
}
