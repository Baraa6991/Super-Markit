import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';
import 'package:supermarkit/presentation/Pages/Home/Products/Add/AddProducts/Cubit/image_packer_cubit.dart';

class ImagePickerField extends StatelessWidget {
  const ImagePickerField({
    super.key,
    required this.hint,
    this.borderRadius = 8,
    this.fillColor = AppColors.primaryColors,
    this.textColor = Colors.white,
    this.borderColor = AppColors.primaryColors,
    this.borderitar = AppColors.primaryColors,
    this.onImagesSelected,
  });

  final String hint;
  final double borderRadius;
  final Color fillColor;
  final Color textColor;
  final Color borderColor;
  final Color borderitar;
  final Function(List<File>)? onImagesSelected; // ✅

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImagePickerCubit, List<File>>(
      builder: (context, files) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.image, color: Colors.white),
              label: Text(
                hint,
                style: TextStyle(color: textColor),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: fillColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                  side: BorderSide(color: borderColor),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onPressed: () async {
                await context.read<ImagePickerCubit>().pickImages();
                final files = context.read<ImagePickerCubit>().state;
                if (onImagesSelected != null && files.isNotEmpty) {
                  onImagesSelected!(files); // ✅ callback هنا
                }
              },
            ),
            SizedBox(height: 10.h),
            if (files.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: files
                    .map((file) => Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: borderitar, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.file(
                              file,
                              width: 80.w,
                              height: 80.w,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ))
                    .toList(),
              ),
          ],
        );
      },
    );
  }
}
