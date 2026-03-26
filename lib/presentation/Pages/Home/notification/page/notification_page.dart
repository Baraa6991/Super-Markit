import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/cubit/notification_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/cubit/notification_state.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/widget/notification_gridview.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();

    return BlocProvider(
      create: (context) {
        final cubit = NotificationCubit();
        cubit.getAllNotifications();
        scrollController.addListener(() {
          if (scrollController.position.pixels >=
                  scrollController.position.maxScrollExtent - 200 &&
              !cubit.isLoadingMore) {
            cubit.loadMoreNotifications();
          }
        });
        return cubit;
      },
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'الإشعارات',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, state) {
            final cubit = context.read<NotificationCubit>();

            if (state is NotificationLoading && cubit.notifications.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is NotificationError) {
              return Center(child: Text(state.message));
            } else if (cubit.notifications.isNotEmpty) {
              return Padding(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  children: [
                    Expanded(
                      child: NotificationGridview(
                        notifications: cubit.notifications,
                        controller: scrollController,
                      ),
                    ),
                    if (cubit.isLoadingMore)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: CircularProgressIndicator(),
                      ),
                    if (!cubit.isLoadingMore && !cubit.hasMore)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "✅ لا يوجد المزيد من الإشعارات",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                  ],
                ),
              );
            } else {
              return const Center(child: Text('لا توجد إشعارات حالياً'));
            }
          },
        ),
      ),
    );
  }
}
