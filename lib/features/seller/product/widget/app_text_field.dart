import 'package:flutter/material.dart';
import 'package:camel_market/util/theme/font_manager.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextAlign textAlign;

  /// 🆕
  final bool readOnly;
  final VoidCallback? onTap;

  /// When false the field shows its value but can't be edited or focused.
  final bool enabled;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.textAlign = TextAlign.right,
    this.readOnly = false,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    const border = Color(0xFFE7E7E7);
    const hintColor = Color(0xFFB9B9B9);

    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textAlign: textAlign,
      onChanged: onChanged,
      validator: validator,

      readOnly: readOnly,
      onTap: onTap,
      enabled: enabled,
      style:
          enabled
              ? null
              : const TextStyle(color: Color(0xFF7F7F7F), fontSize: 15),

      decoration: InputDecoration(
        errorStyle: const TextStyle(
          color: Color(0xFFE53935),
          fontSize: 13,
          fontFamily: FontConstants.fontFamily,
          fontWeight: FontWeight.w500,
        ),
        hintText: hint,
        hintStyle: const TextStyle(color: hintColor, fontSize: 15),
        filled: true,
        fillColor: enabled ? Colors.white : const Color(0xFFF5F5F5),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 18,
          vertical: maxLines > 1 ? 18 : 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: border),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFB89C74), width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFE53935)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.2),
        ),
      ),
    );
  }
}
