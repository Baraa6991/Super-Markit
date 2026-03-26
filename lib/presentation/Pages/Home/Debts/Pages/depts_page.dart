import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/delete_debtore_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/diptor_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Cubit/edit_debtore_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Pages/add_depts.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Pages/show_depts_page.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Pages/delet_depts.dart';
import 'package:supermarkit/presentation/Pages/Home/Debts/Pages/edit_Depts.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class DeptsPage extends StatelessWidget {
  final String token;
  const DeptsPage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DiptorCubit()..fetchAllDiptor(reset: true)),
        BlocProvider(create: (_) => DeleteDebtoreCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'الديون',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocConsumer<DiptorCubit, DiptorState>(
          listener: (context, state) {
            if (state is DiptorError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.masseg),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<DiptorCubit>();

            if (state is DiptorLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is DiptorPaginationLoading || state is DiptorSuccess) {
              final debtors =
                  state is DiptorSuccess
                      ? state.debtorsResponse.data.debtors
                      : (state as DiptorPaginationLoading).debtors;
              if (debtors.isEmpty) {
                return Center(
                  child: Text(
                    "لا يوجد بيانات",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                );
              }

              return NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 200 &&
                      cubit.canLoadMore) {
                    cubit.fetchAllDiptor();
                  }
                  return false;
                },
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.pagebackground,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                      height: 585.h,
                      child: GridView.builder(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        itemCount: debtors.length,
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400.h,
                          childAspectRatio: 2.6,
                          mainAxisSpacing: 20.h,
                          crossAxisSpacing: 20.w,
                        ),
                        itemBuilder: (ctx, index) {
                          final debtor = debtors[index];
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
                              width: double.infinity.w,
                              height: double.infinity.h,
                              widget: ListView(
                                padding: EdgeInsets.symmetric(vertical: 15.h),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20.w,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "الاسم:",
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                color:
                                                    AppColors.backgroundColor,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            AuthText(
                                              text: debtor.name,
                                              size: 18,
                                              color: AppColors.colorsFavorite,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 5.h),

                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "المبلغ الكلي:",
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                color:
                                                    AppColors.backgroundColor,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            AuthText(
                                              text:
                                                  debtor.totalPrice.toString(),
                                              size: 18,
                                              color: AppColors.colorsFavorite,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 5.h),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "محظور:",
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                color:
                                                    AppColors.backgroundColor,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            AuthText(
                                              text:
                                                  debtor.isBlocked
                                                      ? "نعم"
                                                      : "لا",
                                              size: 18,
                                              color:
                                                  debtor.isBlocked
                                                      ? Colors.red
                                                      : AppColors
                                                          .colorsFavorite,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => ShowDeptsPage(
                                          debtorId: debtor.id,
                                          debtorName: debtor.name,
                                          isBlocked:
                                              debtor
                                                  .isBlocked, // ✅ أضفنا هذا السطر
                                        ),
                                  ),
                                );

                                if (result == true) {
                                  context.read<DiptorCubit>().fetchAllDiptor(
                                    reset: true,
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => AddDepts()),
                            );
                            if (result == true) {
                              cubit.fetchAllDiptor(reset: true);
                            }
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
                                  builder:
                                      (_) => BlocProvider.value(
                                        value:
                                            BlocProvider.of<DeleteDebtoreCubit>(
                                              context,
                                            ),
                                        child: DeletDepts(debtors: debtors),
                                      ),
                                ),
                              );
                              if (result == true) {
                                cubit.fetchAllDiptor(reset: true);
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
                                builder:
                                    (_) => MultiBlocProvider(
                                      providers: [
                                        BlocProvider.value(
                                          value: BlocProvider.of<DiptorCubit>(
                                            context,
                                          ),
                                        ),
                                        BlocProvider(
                                          create: (_) => EditDebtoreCubit(),
                                        ),
                                      ],
                                      child: EditDepts(),
                                    ),
                              ),
                            );

                            if (result == true) {
                              cubit.fetchAllDiptor(reset: true);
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
                    if (cubit.isLoading &&
                        !state.toString().contains("DiptorLoading"))
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              );
            }

            if (state is DiptorError) {
              return Center(child: Text(state.masseg));
            }

            return const Center(child: Text("لا يوجد بيانات"));
          },
        ),
      ),
    );
  }
}
