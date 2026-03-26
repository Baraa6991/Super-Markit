import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/receipts_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Model/receipts_model.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Pages/edit_recripts.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Pages/showReceipts.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/delete_receipts_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/delete_receipts_state.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class ReceiptsCard extends StatelessWidget {
  final Receipt receipt;
  const ReceiptsCard({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;

    return BlocConsumer<DeleteReceiptsCubit, DeleteReceiptsState>(
      listener: (context, state) {
        if (state is DeleteReceiptsSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("✅ ${state.message}")));
          context.read<ReceiptsCubit>().fetchAllReceipts(reset: true);
        } else if (state is DeleteReceiptsError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("❌ ${state.message}")));
        }
      },
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primaryColors, width: 3),
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: OnBordingContainer(
            color: AppColors.pagebackground,
            width: double.infinity,
            height: double.infinity,
            widget: Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (receipt.images.isNotEmpty) {
                            showDialog(
                              context: context,
                              builder: (_) {
                                return Dialog(
                                  child: Container(
                                    padding: EdgeInsets.all(10.r),
                                    width: 300.w,
                                    height: 300.h,
                                    child: PageView(
                                      children:
                                          receipt.images.map((img) {
                                            final imageUrl = img.image;
                                            if (imageUrl != null &&
                                                imageUrl.isNotEmpty &&
                                                imageUrl.startsWith('http')) {
                                              return Image.network(
                                                imageUrl,
                                                fit: BoxFit.contain,
                                                errorBuilder:
                                                    (_, __, ___) => Image.asset(
                                                      Images.logo,
                                                      fit: BoxFit.contain,
                                                    ),
                                              );
                                            } else {
                                              return Image.asset(
                                                Images.logo,
                                                fit: BoxFit.contain,
                                              );
                                            }
                                          }).toList(),
                                    ),
                                  ),
                                );
                              },
                            );
                          }
                        },
                        child: Builder(
                          builder: (context) {
                            if (receipt.images.isNotEmpty &&
                                receipt.images.first.image != null &&
                                receipt.images.first.image!.isNotEmpty &&
                                receipt.images.first.image!.startsWith(
                                  'http',
                                )) {
                              return Image.network(
                                receipt.images.first.image!,
                                height: 80.h,
                                width: 80.w,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (_, __, ___) => Image.asset(
                                      Images.logo,
                                      height: 80.h,
                                      width: 80.w,
                                      fit: BoxFit.cover,
                                    ),
                              );
                            } else {
                              return Image.asset(
                                Images.logo,
                                height: 80.h,
                                width: 80.w,
                                fit: BoxFit.cover,
                              );
                            }
                          },
                        ),
                      ),
                      SizedBox(width: 20.w),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text("السعر: "),
                                AuthText(
                                  text: receipt.totalPrice.toString(),
                                  size: 17,
                                  color: AppColors.colorsFavorite,
                                  fontWeight: FontWeight.w700,
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            if (receipt.paymentWay.toLowerCase() != 'cash')
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      const Text("الدفعة الأولى: "),
                                      AuthText(
                                        text: receipt.remainingPrice.toString(),
                                        size: 17,
                                        color: AppColors.colorsFavorite,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 5.h),
                                ],
                              ),
                            Row(
                              children: [
                                const Text("اسم المركز: "),
                                Expanded(
                                  child: AuthText(
                                    text: receipt.nameOfCenter,
                                    size: 17,
                                    color: AppColors.colorsFavorite,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            Row(
                              children: [
                                const Text("طريقة الدفع: "),
                                AuthText(
                                  text:
                                      receipt.paymentWay.toLowerCase() == 'cash'
                                          ? "نقدًا"
                                          : receipt.paymentWay.toLowerCase() ==
                                              'deferred'
                                          ? "آجلًا"
                                          : receipt.paymentWay,
                                  size: 17,
                                  color: AppColors.colorsFavorite,
                                  fontWeight: FontWeight.w700,
                                ),
                              ],
                            ),
                            SizedBox(height: 5.h),
                            AuthText(
                              text: receipt.receiptDateTime,
                              size: 17,
                              color: AppColors.colorsFavorite,
                              fontWeight: FontWeight.w700,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10.w),
                      if (role == "admin")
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
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => EditRecripts(
                                          receiptId: receipt.id,
                                          oldPrice: receipt.totalPrice,
                                          oldPaymentWay: receipt.paymentWay,
                                          oldOwnerName: receipt.nameOfCenter,
                                          oldImages:
                                              receipt.images
                                                  .map((img) => img.image ?? "")
                                                  .toList(),
                                        ),
                                  ),
                                ).then((result) {
                                  if (result == true) {
                                    context
                                        .read<ReceiptsCubit>()
                                        .fetchAllReceipts(reset: true);
                                  }
                                });
                              },
                            ),
                            SizedBox(height: 5.h),
                            OnBordingContainer(
                              width: 50,
                              height: 50,
                              color: AppColors.primaryColors,
                              widget:
                                  state is DeleteReceiptsLoading
                                      ? const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      )
                                      : AuthText(
                                        text: 'حذف',
                                        size: 15,
                                        color: AppColors.pagebackground,
                                        fontWeight: FontWeight.w500,
                                      ),
                              onTap:
                                  state is DeleteReceiptsLoading
                                      ? null
                                      : () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) {
                                            return AlertDialog(
                                              title: const Text("تأكيد الحذف"),
                                              content: const Text(
                                                "هل أنت متأكد من حذف هذه الفاتورة؟",
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed:
                                                      () =>
                                                          Navigator.of(
                                                            ctx,
                                                          ).pop(),
                                                  child: const Text("إلغاء"),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(ctx).pop();
                                                    context
                                                        .read<
                                                          DeleteReceiptsCubit
                                                        >()
                                                        .deleteReceipts(
                                                          id: receipt.id,
                                                        );
                                                  },
                                                  child: const Text(
                                                    "حذف",
                                                    style: TextStyle(
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ],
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
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Showreceipts(receiptId: receipt.id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
