import 'package:flutter/material.dart';

import 'touch_keyboard.dart';

class TouchInputField extends StatelessWidget {
  const TouchInputField({
    super.key,
    required this.controller,
    required this.keyboardType,
    this.labelText,
    this.hintText,
    this.onChanged,
  });

  final TextEditingController controller;
  final TouchKeyboardType keyboardType;
  final String? labelText;
  final String? hintText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await showTouchKeyboard(
          context: context,
          controller: controller,
          type: keyboardType,
          title: labelText,
        );
        onChanged?.call(controller.text);
      },
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          readOnly: true,
          showCursor: true,
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
          ),
        ),
      ),
    );
  }
}
