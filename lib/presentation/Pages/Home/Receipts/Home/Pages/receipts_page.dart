import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/delete_receipts_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/receipts_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/receipts_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/addRecepit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Page/delet_center.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Page/edit_center.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Widget/gridView_receipts.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class ReceiptsPage extends StatelessWidget {
  final String token;
  const ReceiptsPage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ReceiptsCubit()..fetchAllReceipts(reset: true),
        ),
        BlocProvider(create: (_) => DeleteReceiptsCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'الفواتير',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocConsumer<ReceiptsCubit, ReceiptsState>(
          listener: (context, state) {
            if (state is ReceiptsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.masseg),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<ReceiptsCubit>();

            if (state is ReceiptsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ReceiptsPaginationLoading ||
                state is ReceiptsSuccess) {
              final receipts =
                  state is ReceiptsSuccess
                      ? state.receiptResponse.data!.receipts
                      : (state as ReceiptsPaginationLoading).receipts;

              return NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 200 &&
                      cubit.canLoadMore) {
                    cubit.fetchAllReceipts();
                  }
                  return false;
                },
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  children: [
                    GridviewReceipts(receipt: receipts),

                    // 🔹 أزرار التحكم
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => Addrecepit()),
                            );
                            cubit.fetchAllReceipts(reset: true);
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
                              // فتح صفحة حذف المركز وانتظار النتيجة
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DeletCenter(),
                                ),
                              );

                              // إذا تم الحذف بنجاح (DeletCenter يعيد true)
                              if (result == true) {
                                // تحديث الفواتير تلقائيًا
                                cubit.fetchAllReceipts(reset: true);
                              }
                            },
                            icon: Icon(
                              Icons.disabled_by_default_outlined,
                              color: AppColors.red,
                              size: 50.sp,
                            ),
                          ),
                        if (role == "admin")
                          IconButton(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => EditCenter()),
                              );
                              cubit.fetchAllReceipts(reset: true);
                            },
                            icon: Icon(
                              Icons.edit_calendar_outlined,
                              color: AppColors.amber,
                              size: 50.sp,
                            ),
                          ),
                      ],
                    ),

                    // 🔹 لودنغ صغير في أسفل الصفحة أثناء الباجينيشن
                    if (cubit.isLoading &&
                        !state.toString().contains("ReceiptsLoading"))
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              );
            }

            if (state is ReceiptsError) {
              return Center(child: Text(state.masseg));
            }

            return const Center(child: Text("لا يوجد بيانات"));
          },
        ),
      ),
    );
  }
}
