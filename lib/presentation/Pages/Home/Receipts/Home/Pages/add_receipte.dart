import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/add_receipts_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/add_receipts_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/model/center_model.dart';

import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_textFiald.dart';

import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

class AddReceipte extends StatelessWidget {
  const AddReceipte({super.key});

  @override
  Widget build(BuildContext context) {
    final totalPriceCtrl = TextEditingController();
    final firstPaymentCtrl = TextEditingController();
    final receiptDateCtrl = TextEditingController();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GetCenterCubit()..fetchCenter()),
        BlocProvider(create: (_) => AddReceiptsCubit()),
        BlocProvider(create: (_) => ImagePickerCubit()),
        BlocProvider(create: (_) => PamantAddCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'اضافة الفاتورة',
            size: 30,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            SizedBox(height: 40.h),

            // صور
            BlocBuilder<ImagePickerCubit, List<dynamic>>(
              builder: (context, images) {
                return ImagePickerField(
                  hint: "أدخل الصور",
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  borderColor: AppColors.primaryColors,
                  borderitar: AppColors.primaryColors,
                );
              },
            ),

            SizedBox(height: 20.h),

            // الحقول حسب طريقة الدفع
            BlocBuilder<PamantAddCubit, String?>(
              builder: (context, selectedPaymentWay) {
                return Column(
                  children: [
                    // السعر الكلي (دائم)
                    CustomTextField(
                      controller: totalPriceCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      borderRadius: 15,
                      fillColor: AppColors.pagebackground,
                      textColor: AppColors.backgroundColor,
                      hint: 'أدخل السعر الكلي للفاتورة',
                      borderColor: AppColors.primaryColors,
                    ),
                    SizedBox(height: 20.h),

                    if (selectedPaymentWay == "آجلًا")
                      CustomTextField(
                        controller: firstPaymentCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        borderRadius: 15,
                        fillColor: AppColors.pagebackground,
                        textColor: AppColors.backgroundColor,
                        hint: 'أدخل الدفعة الأولى',
                        borderColor: AppColors.primaryColors,
                      ),
                  ],
                );
              },
            ),

            SizedBox(height: 5.h),

            // Dropdown طريقة الدفع
            BlocBuilder<PamantAddCubit, String?>(
              builder: (context, selectedCategory) {
                return DropdownButtonFormField2<String>(
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pagebackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: AppColors.primaryColors,
                      ),
                    ),
                  ),
                  hint: Text(
                    'طريقة الدفع',
                    style: TextStyle(color: AppColors.backgroundColor),
                  ),
                  items:
                      context
                          .read<PamantAddCubit>()
                          .pamantAddCubit
                          .map(
                            (String category) => DropdownMenuItem<String>(
                              value: category,
                              child: Text(
                                category,
                                style: TextStyle(
                                  color: AppColors.backgroundColor,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                  value: selectedCategory,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      context.read<PamantAddCubit>().selectReceiptspamaeyAdd(
                        newValue,
                      );
                    }
                  },
                );
              },
            ),

            SizedBox(height: 20.h),

            // اختيار المركز/المالك
            BlocBuilder<GetCenterCubit, GetCenterState>(
              builder: (context, state) {
                if (state is CenterLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is CenterSuccess) {
                  return DropdownButtonFormField2<Owner>(
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Colors.green,
                          width: 2,
                        ),
                      ),
                    ),
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    hint: const Text(
                      'اختر المركز',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    items:
                        state.owner
                            .map(
                              (cat) => DropdownMenuItem<Owner>(
                                value: cat,
                                child: Text(
                                  cat.name,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        context.read<GetCenterCubit>().selectCenter(value);
                      }
                    },
                  );
                } else if (state is CenterError) {
                  return Text(
                    "❌ ${state.message}",
                    style: const TextStyle(color: Colors.green),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            SizedBox(height: 20.h),

            // تاريخ الفاتورة (اختياري)
            CustomTextField(
              controller: receiptDateCtrl,
              keyboardType: TextInputType.emailAddress,
              borderRadius: 15,
              fillColor: AppColors.pagebackground,
              textColor: AppColors.backgroundColor,
              hint: 'أدخل تاريخ الفاتورة',
              borderColor: AppColors.primaryColors,
            ),

            SizedBox(height: 20.h),

            BlocConsumer<AddReceiptsCubit, AddReceiptsState>(
              listener: (context, state) {
                if (state is AddReceiptsLoading) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("⏳ جاري إضافة الفاتورة...")),
                  );
                } else if (state is AddReceiptsSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("✅ تم إضافة الفاتورة ")),
                  );

                  int count = 0;
                  Navigator.of(context).popUntil((route) => count++ >= 2);
                } else if (state is AddReceiptsError) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("❌ ${state.masseg}")));
                }
              },
              builder: (context, state) {
                return OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.primaryColors,
                  widget: AuthText(
                    text:
                        state is AddReceiptsLoading
                            ? 'جاري الإضافة...'
                            : 'إضافة',
                    size: 20,
                    color: AppColors.pagebackground,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap:
                      state is AddReceiptsLoading
                          ? null
                          : () async {
                            final totalPrice =
                                int.tryParse(totalPriceCtrl.text) ?? 0;
                            final firstPayment =
                                int.tryParse(firstPaymentCtrl.text) ?? 0;

                            final uiPaymentWay =
                                context.read<PamantAddCubit>().state ?? '';
                            final paymentWayApi =
                                uiPaymentWay == "نقداً"
                                    ? "cash"
                                    : uiPaymentWay == "آجلًا"
                                    ? "deferred"
                                    : "";
                            final owner =
                                context.read<GetCenterCubit>().selectedCenter;
                            final images =
                                context.read<ImagePickerCubit>().state;
                            final imagePaths =
                                images.map((file) => file.path).toList();

                            if (totalPrice <= 0 ||
                                paymentWayApi.isEmpty ||
                                owner == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "❌ تأكد من إدخال جميع البيانات",
                                  ),
                                ),
                              );
                              return;
                            }

                            if (paymentWayApi == "deferred") {
                              if (firstPayment <= 0 ||
                                  firstPayment > totalPrice) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("❌ الدفعة الأولى غير صالحة"),
                                  ),
                                );
                                return;
                              }
                            }

                            context.read<AddReceiptsCubit>().addReceipts(
                              price: totalPrice,
                              ownerId: owner.id,

                              paymentWay: paymentWayApi,
                              paidAmount:
                                  paymentWayApi == "deferred"
                                      ? firstPayment
                                      : null,
                              imagePaths: imagePaths,
                            );
                          },
                );
              },
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class PamantAddCubit extends Cubit<String?> {
  PamantAddCubit() : super(null);
  final List<String> pamantAddCubit = ['نقداً', 'آجلًا'];
  void selectReceiptspamaeyAdd(String pamantAddCubit) => emit(pamantAddCubit);
}
