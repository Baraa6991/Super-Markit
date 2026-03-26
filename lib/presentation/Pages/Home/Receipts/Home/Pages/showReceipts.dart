import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supermarkit/Core/SharedPreferences/SharedPreferencesHelper.dart';
import 'package:supermarkit/Core/constant/app_Images.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/receipts_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/receipts_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Payment/Cubit/add_payment_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Payment/Cubit/add_payment_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Payment/Cubit/delete_payment_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Payment/Cubit/delete_payment_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Payment/Cubit/edit_payment_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Payment/Cubit/edit_payment_state.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class Showreceipts extends StatelessWidget {
  final int receiptId;

  const Showreceipts({super.key, required this.receiptId});

  @override
  Widget build(BuildContext context) {
    final role = AppSharedPreferences.getRole;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AddPaymentCubit()),
        BlocProvider(
          create: (_) => ReceiptsCubit()..fetchReceiptDetails(receiptId),
        ),
      ],
      child: BlocBuilder<ReceiptsCubit, ReceiptsState>(
        builder: (context, state) {
          if (state is ReceiptsLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is ReceiptDetailsLoaded) {
            final receipt = state.receipt;

            return Scaffold(
              backgroundColor: AppColors.pagebackground,
              appBar: AppBar(
                backgroundColor: AppColors.pagebackground,
                centerTitle: true,
                title: AuthText(
                  text: 'تفاصيل الفاتورة',
                  size: 30,
                  color: AppColors.backgroundColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              body: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                children: [
                  // صور الفاتورة
                  GestureDetector(
                    onTap: () {
                      if (receipt.images.isNotEmpty) {
                        showDialog(
                          context: context,
                          builder:
                              (_) => Dialog(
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
                              ),
                        );
                      }
                    },
                    child: Builder(
                      builder: (_) {
                        if (receipt.images.isNotEmpty &&
                            receipt.images.first.image != null &&
                            receipt.images.first.image!.isNotEmpty &&
                            receipt.images.first.image!.startsWith('http')) {
                          return Image.network(
                            receipt.images.first.image!,
                            height: 200.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Image.asset(
                                  Images.logo,
                                  height: 200.h,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                          );
                        } else {
                          return Image.asset(
                            Images.logo,
                            height: 200.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          );
                        }
                      },
                    ),
                  ),

                  SizedBox(height: 20.h),

                  _buildInfoRow("المبلغ الكلي:", "${receipt.totalPrice}"),
                  if (receipt.paymentWay.toLowerCase() != "cash")
                    _buildInfoRow("المتبقي:", "${receipt.remainingPrice ?? 0}"),
                  _buildInfoRow("المتجر:", receipt.nameOfCenter),
                  _buildInfoRow(
                    "طريقة الدفع:",
                    receipt.paymentWay.toLowerCase() == 'cash'
                        ? "نقدًا"
                        : receipt.paymentWay.toLowerCase() == 'deferred'
                        ? "آجلًا"
                        : receipt.paymentWay,
                  ),

                  _buildInfoRow("التاريخ:", receipt.receiptDateTime),
                  SizedBox(height: 20.h),

                  // إضافة دفعة
                  if (receipt.paymentWay.toLowerCase() != "cash")
                    Align(
                      alignment: Alignment.centerRight,
                      child: BlocConsumer<AddPaymentCubit, AddPaymentState>(
                        listener: (context, state) {
                          if (state is AddPaymentSuccess) {
                            Navigator.pop(context); // اغلاق الـ dialog
                            context.read<ReceiptsCubit>().fetchReceiptDetails(
                              receipt.id,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.message),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else if (state is AddPaymentError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.error),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        builder: (context, state) {
                          return IconButton(
                            onPressed: () {
                              final cubit = context.read<AddPaymentCubit>();

                              showDialog(
                                context: context,
                                builder: (_) {
                                  final amountController =
                                      TextEditingController();
                                  return AlertDialog(
                                    title: Text("إضافة دفعة جديدة"),
                                    content: TextField(
                                      controller: amountController,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        hintText: "أدخل مبلغ الدفع",
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: Text("إلغاء"),
                                      ),
                                      BlocBuilder<
                                        AddPaymentCubit,
                                        AddPaymentState
                                      >(
                                        bloc:
                                            cubit, // هنا نمرر الـ cubit مباشرة
                                        builder: (context, state) {
                                          return TextButton(
                                            onPressed:
                                                state is AddPaymentLoading
                                                    ? null
                                                    : () {
                                                      final int? paidAmount =
                                                          int.tryParse(
                                                            amountController
                                                                .text
                                                                .trim(),
                                                          );
                                                      if (paidAmount == null)
                                                        return;
                                                      cubit.addPayment(
                                                        receiptId: receipt.id,
                                                        paidAmount: paidAmount,
                                                      );
                                                    },
                                            child:
                                                state is AddPaymentLoading
                                                    ? SizedBox(
                                                      height: 20,
                                                      width: 20,
                                                      child:
                                                          CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                          ),
                                                    )
                                                    : Text("تأكيد"),
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            icon: Icon(
                              Icons.add_box_outlined,
                              color: AppColors.primaryColors,
                              size: 40,
                            ),
                          );
                        },
                      ),
                    ),

                  // عرض الدفعات
                  ...receipt.receiptPayments.map(
                    (p) => ListTile(
                      leading: Icon(
                        Icons.payment,
                        color: AppColors.primaryColors,
                      ),
                      title: Text("المبلغ المدفوع: ${p.paidAmount}"),
                      subtitle: Text("بتاريخ: ${p.paidAt}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // تعديل الدفعة
                          IconButton(
                            icon: Icon(Icons.edit, color: AppColors.amber),
                            onPressed: () {
                              final editController = TextEditingController(
                                text: p.paidAmount.toString(),
                              );
                              final parentContext = context;
                              showDialog(
                                context: context,
                                builder:
                                    (dialogContext) => BlocProvider(
                                      create: (_) => UpdatePaymentCubit(),
                                      child: BlocConsumer<
                                        UpdatePaymentCubit,
                                        UpdatePaymentState
                                      >(
                                        listener: (updateCtx, uState) {
                                          if (uState is UpdatePaymentSuccess) {
                                            Navigator.of(dialogContext).pop();
                                            parentContext
                                                .read<ReceiptsCubit>()
                                                .fetchReceiptDetails(
                                                  receipt.id,
                                                );
                                            ScaffoldMessenger.of(
                                              parentContext,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(uState.message),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          } else if (uState
                                              is UpdatePaymentError) {
                                            ScaffoldMessenger.of(
                                              parentContext,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(uState.error),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        },
                                        builder: (updateCtx, uState) {
                                          return AlertDialog(
                                            title: Text("تعديل قيمة الدفعة"),
                                            content: TextField(
                                              controller: editController,
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: InputDecoration(
                                                hintText: "أدخل المبلغ الجديد",
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed:
                                                    () =>
                                                        Navigator.of(
                                                          dialogContext,
                                                        ).pop(),
                                                child: Text("إلغاء"),
                                              ),
                                              TextButton(
                                                onPressed:
                                                    uState is UpdatePaymentLoading
                                                        ? null
                                                        : () {
                                                          final newAmount =
                                                              int.tryParse(
                                                                editController
                                                                    .text
                                                                    .trim(),
                                                              );
                                                          if (newAmount == null)
                                                            return;
                                                          updateCtx
                                                              .read<
                                                                UpdatePaymentCubit
                                                              >()
                                                              .updatePayment(
                                                                paymentId: p.id,
                                                                receiptId:
                                                                    receipt.id,
                                                                paidAmount:
                                                                    newAmount,
                                                              );
                                                        },
                                                child:
                                                    uState is UpdatePaymentLoading
                                                        ? SizedBox(
                                                          height: 20,
                                                          width: 20,
                                                          child:
                                                              CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                              ),
                                                        )
                                                        : Text("تأكيد"),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                              );
                            },
                          ),
                          // حذف الدفعة
                          if (role == "admin")
                            BlocProvider(
                              create: (_) => DeletPaymentCubit(),
                              child: BlocConsumer<
                                DeletPaymentCubit,
                                DeletPaymentState
                              >(
                                listener: (context, state) {
                                  if (state is DeletPaymentSuccess) {
                                    context
                                        .read<ReceiptsCubit>()
                                        .fetchReceiptDetails(receipt.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(state.message),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  } else if (state is DeletPaymentError) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(state.message),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                builder: (context, state) {
                                  return IconButton(
                                    icon:
                                        state is DeletPaymentLoading
                                            ? SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.red,
                                              ),
                                            )
                                            : Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                    onPressed:
                                        state is DeletPaymentLoading
                                            ? null
                                            : () {
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (_) => AlertDialog(
                                                      title: Text(
                                                        "تأكيد الحذف",
                                                      ),
                                                      content: Text(
                                                        "هل تريد حذف هذه الدفعة؟",
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed:
                                                              () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                  ),
                                                          child: Text("إلغاء"),
                                                        ),
                                                        TextButton(
                                                          onPressed: () {
                                                            context
                                                                .read<
                                                                  DeletPaymentCubit
                                                                >()
                                                                .deletePayment(
                                                                  id: p.id,
                                                                );
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                          },
                                                          child: Text(
                                                            "نعم، حذف",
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
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                ],
              ),
            );
          }

          if (state is ReceiptsError) {
            return Scaffold(body: Center(child: Text("خطأ: ${state.masseg}")));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20.sp,
              color: AppColors.backgroundColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          AuthText(
            text: value,
            size: 20,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}
