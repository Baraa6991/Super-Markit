import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supermarkit/Core/constant/app_colors.dart';

class PaymentField extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;
  final Color color1;
  final Color color2;
  final Color color3;

  const PaymentField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onRemove,
    required this.color1,
    required this.color2,
    required this.color3,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            initialValue: value,
            onChanged: onChanged,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: 'أدخل قيمة الدفعة',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: color1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: color2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: color3),
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.delete, color: AppColors.red),
          onPressed: onRemove,
        ),
      ],
    );
  }
}