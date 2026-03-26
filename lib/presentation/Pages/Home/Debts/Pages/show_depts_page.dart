import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/delete_den_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/delete_den_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Pages/add_den.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Pages/edit_den.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class ShowDeptsPage extends StatelessWidget {
  final int debtorId;
  final String debtorName;
  final bool isBlocked;

  const ShowDeptsPage({
    super.key,
    required this.debtorId,
    required this.debtorName,
    required this.isBlocked,
  });

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;

    return BlocProvider(
      create: (_) => DiptorCubit()..fetchAllDiptor(reset: true),
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: debtorName,
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocBuilder<DiptorCubit, DiptorState>(
          builder: (context, state) {
            final cubit = context.read<DiptorCubit>();

            if (state is DiptorLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is DiptorError) {
              return Center(
                child: Text(
                  state.masseg,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            final debts = cubit.getDebtsByDebtorId(debtorId);

            return NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                if (scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200 &&
                    cubit.canLoadMore) {
                  print('📦 Loading next page...');
                  cubit.fetchAllDiptor();
                }
                return false;
              },
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.pagebackground,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    height: 620.h,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      itemCount: debts.length,
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 400.h,
                        childAspectRatio: 2.4,
                        mainAxisSpacing: 20.h,
                        crossAxisSpacing: 20.w,
                      ),
                      itemBuilder: (ctx, index) {
                        return BlocProvider(
                          create: (_) => DeleteDenCubit(),
                          child: BlocConsumer<DeleteDenCubit, DeleteDenState>(
                            listener: (context, state) {
                              if (state is DeleteDenSuccess) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(state.message),
                                    backgroundColor: Colors.green,
                                  ),
                                );

                                Navigator.pop(context, true);
                              } else if (state is DeleteDenError) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(state.message),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            builder: (context, state) {
                              final debtor = debts[index];
                              return Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.primaryColors,
                                    width: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(15.r),
                                ),
                                child: OnBordingContainer(
                                  color: AppColors.pagebackground,
                                  width: double.infinity,
                                  height: double.infinity,
                                  widget: ListView(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 15.h,
                                    ),
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 20.w,
                                        ),
                                        child: Row(
                                          children: [
                                            Flexible(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  _buildRow(
                                                    "الوصف:",
                                                    debtor.description,
                                                  ),
                                                  SizedBox(height: 5.h),
                                                  _buildRow(
                                                    "المبلغ:",
                                                    debtor.price,
                                                  ),
                                                  SizedBox(height: 5.h),
                                                  _buildRow(
                                                    "تاريخ الدين:",
                                                    debtor.createdAt,
                                                  ),
                                                  SizedBox(height: 5.h),
                                                  _buildRow(
                                                    "تاريخ الاستحقاق:",
                                                    debtor.availableUntil,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 5.w),
                                            Column(
                                              children: [
                                                OnBordingContainer(
                                                  width: 50,
                                                  height: 50,
                                                  color:
                                                      AppColors.primaryColors,
                                                  widget: AuthText(
                                                    text: 'تعديل',
                                                    size: 15,
                                                    color:
                                                        AppColors
                                                            .pagebackground,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  onTap: () async {
                                                    final result = await Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder:
                                                            (
                                                              _,
                                                            ) => BlocProvider.value(
                                                              value:
                                                                  BlocProvider.of<
                                                                    DiptorCubit
                                                                  >(context),
                                                              child: EditDen(
                                                                debt: debtor,
                                                                debtorId:
                                                                    debtorId,
                                                              ),
                                                            ),
                                                      ),
                                                    );

                                                    if (result == true) {
                                                      Navigator.pop(
                                                        context,
                                                        true,
                                                      );
                                                    }
                                                  },
                                                ),

                                                SizedBox(height: 5.h),

                                                // زر الحذف (فوري)
                                                if (role == "admin")
                                                  OnBordingContainer(
                                                    width: 50,
                                                    height: 50,
                                                    color:
                                                        AppColors.primaryColors,
                                                    widget:
                                                        state is DeleteDenLoading
                                                            ? const CircularProgressIndicator(
                                                              color:
                                                                  Colors.white,
                                                            )
                                                            : AuthText(
                                                              text: 'حذف',
                                                              size: 15,
                                                              color:
                                                                  AppColors
                                                                      .pagebackground,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                    onTap:
                                                        state is DeleteDenLoading
                                                            ? null
                                                            : () {
                                                              // تنفيذ الحذف مباشرة بدون تأكيد
                                                              context
                                                                  .read<
                                                                    DeleteDenCubit
                                                                  >()
                                                                  .deleteDen(
                                                                    id:
                                                                        debtor
                                                                            .id,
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
                                  onTap: () {},
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  // زر الإضافة
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () async {
                        if (isBlocked) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                "لا يمكن إضافة دين لهذا المستخدم لأنه محظور.",
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return; // ⛔ إيقاف العملية
                        }

                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddDen(debtorId: debtorId),
                          ),
                        );

                        if (result == true) {
                          Navigator.pop(context, true);
                        }
                      },
                      icon: Icon(
                        Icons.add_box_outlined,
                        color:
                            isBlocked
                                ? Colors.grey
                                : AppColors
                                    .primaryColors, 
                        size: 50.sp,
                      ),
                    ),
                  ),

                  // مؤشر تحميل أثناء الباجينيشن فقط
                  if (cubit.isLoading && state is! DiptorLoading)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: const Center(
                        child: SizedBox(
                          height: 30,
                          width: 30,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

Widget _buildRow(String title, String value) {
  return Row(
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          color: AppColors.backgroundColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      AuthText(
        text: value,
        size: 13,
        color: AppColors.colorsFavorite,
        fontWeight: FontWeight.w700,
      ),
    ],
  );
}
