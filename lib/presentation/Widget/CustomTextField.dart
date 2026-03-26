import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;

  // سلوك الإدخال
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool readOnly;
  final VoidCallback? onTap;

  // إظهار/إخفاء
  final bool obscureText;
  final bool toggleObscure;

  // ديكور
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? borderColor;
  final Color? textColor;
  final Color? hintColor;
  final Color? fillColor;
  final double borderRadius;

  // نصوص / تحكم
  final String? errorText;
  final String? hint;
  final void Function(String)? onChanged;

  // أسطر وطول
  final int? minLines;
  final int? maxLines; // إن أردتها حقلًا متعدّد الأسطر
  final int? maxLength;

  const CustomTextField({
    super.key,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.textInputAction,
    this.readOnly = false,
    this.onTap,

    this.obscureText = false,
    this.toggleObscure = false,

    this.prefixIcon,
    this.suffixIcon,
    this.borderColor,
    this.textColor,
    this.hintColor,
    this.fillColor,
    this.borderRadius = 12,

    this.errorText,
    this.hint,
    this.onChanged,

    this.minLines,
    this.maxLines = 1,
    this.maxLength,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final Color fillColor = widget.fillColor ?? AppColors.backgroundColor;
    final Color borderColor = widget.borderColor ?? AppColors.colorshintSearsh;
    final Color textColor = widget.textColor ?? AppColors.backgroundColor;
    final Color hintColor = widget.hintColor ?? AppColors.subtitleColor;

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius.r),
      borderSide: BorderSide(color: borderColor),
    );

    return SizedBox(
      // إن كانت متعددة الأسطر، لا نفرض ارتفاع ثابت
      height: (widget.maxLines != null && widget.maxLines! > 1) ? null : 50.h,
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        textInputAction: widget.textInputAction,
        readOnly: widget.readOnly,
        onTap: widget.onTap,

        onChanged: widget.onChanged,
        maxLines: widget.obscureText ? 1 : widget.maxLines,
        minLines: widget.minLines,
        maxLength: widget.maxLength,
        style: TextStyle(color: textColor),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,

        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: TextStyle(color: hintColor),
          errorText: widget.errorText,
          filled: true,
          fillColor: fillColor,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 16,
          ),

          // ✅ احذف الـ prefixIcon من هنا تماماً
          prefixIcon: null,

          // ✅ ضع الأيقونة في الجهة اليمنى حتى مع الاتجاه RTL
          suffixIcon:
              widget.toggleObscure
                  ? IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility : Icons.visibility_off,
                      color: hintColor,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )
                  : widget.suffixIcon,

          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: borderColor, width: 1.w),
          ),
        ),
      ),
    );
  }
}
