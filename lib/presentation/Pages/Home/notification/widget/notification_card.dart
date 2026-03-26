import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/presentation/Pages/Home/notification/model/notification_model.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class NotificationCard extends StatelessWidget {
  final NotificationItem notification;

  const NotificationCard({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: notification.isRead == 1 ? Colors.grey : Colors.green,
          width: 3,
        ),
        borderRadius: BorderRadius.all(Radius.circular(20.r)),
      ),
      child: Padding(
        padding: EdgeInsets.all(8.0.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AuthText(
                  text: notification.user,
                  size: 20,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                AuthText(
                  text: notification.createdAt,
                  size: 16,
                  color: Colors.black54,
                  fontWeight: FontWeight.w400,
                ),
              ],
            ),
            SizedBox(height: 10.h),
            AuthText(
              text: notification.body,
              size: 15,
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ],
        ),
      ),
    );
  }
}
