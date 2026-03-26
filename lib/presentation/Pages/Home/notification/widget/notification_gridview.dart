import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/model/notification_model.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/widget/notification_card.dart';

class NotificationGridview extends StatelessWidget {
  final List<NotificationItem> notifications;
  final ScrollController controller;

  const NotificationGridview({
    super.key,
    required this.notifications,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.pagebackground, width: 3),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: GridView.builder(
        controller: controller,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        itemCount: notifications.length,
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 400.w,
          childAspectRatio: 1.5.r,
          mainAxisSpacing: 20.h,
          crossAxisSpacing: 20.w,
        ),
        itemBuilder: (ctx, index) {
          final notification = notifications[index];
          return NotificationCard(notification: notification);
        },
      ),
    );
  }
}
