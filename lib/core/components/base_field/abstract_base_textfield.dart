import 'package:flutter/material.dart';

abstract class BaseTextField extends StatelessWidget {
  final String? labelText;
  final String hintText;
  final bool isEnable;
  final bool isLabel;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final String? errorText;
  final bool dismissKeyboardOnTapOutside;
  final TextEditingController? controller;

  const BaseTextField({
    super.key,
    this.labelText,
    required this.hintText,
    this.isEnable = true,
    this.isLabel = false,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.errorText,
    this.dismissKeyboardOnTapOutside = false,
    this.controller,
  });

  // Method umum untuk menangani onFieldSubmitted
  void handleFieldSubmitted(BuildContext context) {
    if (textInputAction == TextInputAction.next) {
      FocusScope.of(context).nextFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void handleTapOutside(BuildContext context) {
    if (dismissKeyboardOnTapOutside) {
      FocusScope.of(context).unfocus();
    }
  }

  // Method abstrak yang harus diimplementasikan oleh subclass
  @protected
  Widget buildField(BuildContext context);

  @override
  Widget build(BuildContext context) => buildField(context);
}
