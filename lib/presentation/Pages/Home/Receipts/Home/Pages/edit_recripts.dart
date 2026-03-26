import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_textFiald.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/edit_receipts_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Home/Cubit/edit_receipts_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_cubit.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/Cubit/get_center_state.dart';
import 'package:supermarkit/presentation/Pages/Home/Receipts/Owner/model/center_model.dart';
import 'package:supermarkit/presentation/Widget/Container.dart';
import 'package:supermarkit/presentation/Widget/CustomTextField.dart';
import 'package:supermarkit/presentation/Widget/authText.dart';

// ✅ Cubit خاص بطريقة الدفع (في حال أردت مستقبلاً السماح بتغييرها)
class PaymentWayCubit extends Cubit<String?> {
  PaymentWayCubit() : super(null);

  final List<String> paymentOptions = ["cash", "deferred"];
  void selectPayment(String value) => emit(value);
}

class EditRecripts extends StatelessWidget {
  final int receiptId;
  final int oldPrice;
  final String oldPaymentWay;
  final String oldOwnerName;
  final List<String> oldImages;

  const EditRecripts({
    super.key,
    required this.receiptId,
    required this.oldPrice,
    required this.oldPaymentWay,
    required this.oldOwnerName,
    required this.oldImages,
  });

  @override
  Widget build(BuildContext context) {
    final totalPriceController = TextEditingController(
      text: oldPrice.toString(),
    );
    final fixedPaymentWay = oldPaymentWay; 

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ImagePickerCubit()),
        BlocProvider(create: (_) => PaymentWayCubit()),
        BlocProvider(create: (_) => GetCenterCubit()..fetchCenter()),
        BlocProvider(create: (_) => EditReceiptsCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.pagebackground,
        appBar: AppBar(
          backgroundColor: AppColors.pagebackground,
          centerTitle: true,
          title: AuthText(
            text: 'تعديل الفاتورة',
            size: 28,
            color: AppColors.backgroundColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocConsumer<EditReceiptsCubit, EditReceiptsState>(
          listener: (context, state) {
            if (state is EditReceiptsSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("✅ ${state.message}")));
              Navigator.pop(context, true);
            } else if (state is EditReceiptsError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("❌ ${state.message}")));
            }
          },
          builder: (context, state) {
            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
              children: [
                // 🖼️ صور الفاتورة
                BlocProvider(
                  create: (_) => ImagePickerCubit(),
                  child: ImagePickerField(
                    hint: "اختر صور الفاتورة",
                    borderRadius: 15,
                    fillColor: AppColors.pagebackground,
                    textColor: AppColors.backgroundColor,
                    borderColor: AppColors.amber,
                    borderitar: AppColors.amber,
                  ),
                ),
                SizedBox(height: 25.h),

                // 💰 السعر الكلي
                CustomTextField(
                  controller: totalPriceController,
                  keyboardType: TextInputType.number,
                  borderRadius: 15,
                  fillColor: AppColors.pagebackground,
                  textColor: AppColors.backgroundColor,
                  hint: 'أدخل السعر الكلي للفاتورة',
                  borderColor: AppColors.amber,
                ),
                SizedBox(height: 25.h),

                // 💳 طريقة الدفع (ثابتة)
                DropdownButtonFormField2<String>(
                  isExpanded: true,
                  value: fixedPaymentWay,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pagebackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: AppColors.amber),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: fixedPaymentWay,
                      child: Text(
                        fixedPaymentWay == "cash" ? "نقدًا" : "آجلًا",
                        style: TextStyle(color: AppColors.backgroundColor),
                      ),
                    ),
                  ],
                  onChanged: null, 
                ),
                SizedBox(height: 25.h),

               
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
                              color: AppColors.amber,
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
                        hint: Text(
                          oldOwnerName,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        items:
                            state.owner
                                .map(
                                  (owner) => DropdownMenuItem<Owner>(
                                    value: owner,
                                    child: Text(
                                      owner.name,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged: (selectedOwner) {
                          if (selectedOwner != null) {
                            context.read<GetCenterCubit>().selectCenter(
                              selectedOwner,
                            );
                          }
                        },
                      );
                    } else if (state is CenterError) {
                      return Text(
                        "❌ ${state.message}",
                        style: const TextStyle(color: Colors.red),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                SizedBox(height: 40.h),

                // 🔘 زر التحديث
                OnBordingContainer(
                  width: 150,
                  height: 60,
                  color: AppColors.amber,
                  widget:
                      state is EditReceiptsLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : AuthText(
                            text: 'تحديث',
                            size: 20,
                            color: AppColors.pagebackground,
                            fontWeight: FontWeight.w600,
                          ),
                  onTap:
                      state is EditReceiptsLoading
                          ? null
                          : () {
                            final owner =
                                context.read<GetCenterCubit>().selectedCenter;
                            final price =
                                int.tryParse(
                                  totalPriceController.text.trim(),
                                ) ??
                                0;

                            if (owner == null || price == 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "⚠️ الرجاء إعادة اختيار المركز ",
                                  ),
                                ),
                              );
                              return;
                            }

                            context.read<EditReceiptsCubit>().editReceipts(
                              id: receiptId,
                              price: price,
                              paymentWay: fixedPaymentWay,
                              ownerId: owner.id,
                            );
                          },
                ),
                SizedBox(height: 30.h),
              ],
            );
          },
        ),
      ),
    );
  }
}
