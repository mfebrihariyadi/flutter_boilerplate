import 'package:flutter/material.dart';

import 'abstract_base_textfield.dart';
import 'enum_base_field.dart';

class TextInputField extends BaseTextField {
  final TextType textType;
  final int maxLines;
  final bool isHide;
  final void Function()? onPressed;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final bool? autocorrect;
  final bool? enableSuggestions;
  final InputDecoration? decoration;
  final TextStyle? style;

  const TextInputField({
    super.key,
    super.labelText,
    required super.hintText,
    super.isEnable,
    super.isLabel,
    super.textInputAction,
    super.focusNode,
    super.errorText,
    super.dismissKeyboardOnTapOutside,
    super.controller,
    this.textType = TextType.text,
    this.maxLines = 1,
    this.isHide = false,
    this.onPressed,
    this.validator,
    this.onChanged,
    this.prefixIcon,
    this.autofillHints,
    this.onFieldSubmitted,
    this.autocorrect,
    this.enableSuggestions,
    this.decoration,
    this.style,
  }) : assert(maxLines > 0);

  @override
  Widget buildField(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextFormField(
      style: style,
      enabled: isEnable,
      obscureText: textType == TextType.password ? isHide : false,
      keyboardType: _getKeyboardType(),
      controller: controller,
      focusNode: focusNode,
      textInputAction: textInputAction,
      maxLines: textType == TextType.password ? 1 : maxLines,
      onChanged: onChanged,
      autofillHints: autofillHints,
      onFieldSubmitted: onFieldSubmitted,
      autocorrect: autocorrect ?? textType == TextType.text,
      enableSuggestions: enableSuggestions ?? textType != TextType.password,
      onTapOutside: dismissKeyboardOnTapOutside
          ? (_) => handleTapOutside(context)
          : null,
      validator: validator ?? _validateInput,
      decoration:
          (decoration ??
                  InputDecoration(
                    filled: true,
                    fillColor: Color.alphaBlend(
                      scheme.primary.withValues(alpha: .065),
                      scheme.surface,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    labelStyle: TextStyle(color: scheme.onSurfaceVariant),
                    prefixIconColor: scheme.primary,
                    suffixIconColor: scheme.onSurfaceVariant,
                    errorMaxLines: 4,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(
                        color: scheme.primary.withValues(alpha: .16),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(color: scheme.primary, width: 1.5),
                    ),
                  ))
              .copyWith(
                hintText: hintText,
                labelText: isLabel ? labelText : null,
                prefixIcon: prefixIcon,
                suffixIcon: onPressed == null
                    ? null
                    : IconButton(
                        onPressed: isEnable ? onPressed : null,
                        tooltip: textType == TextType.password
                            ? (isHide
                                  ? 'Tampilkan password'
                                  : 'Sembunyikan password')
                            : 'Hapus teks',
                        icon: Icon(
                          textType == TextType.password
                              ? (isHide
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined)
                              : Icons.clear,
                        ),
                      ),
                errorText: errorText,
              ),
    );
  }

  TextInputType? _getKeyboardType() {
    switch (textType) {
      case TextType.number:
        return TextInputType.number;
      case TextType.email:
        return TextInputType.emailAddress;
      case TextType.password:
        return TextInputType.visiblePassword;
      default:
        return null;
    }
  }

  String? _validateInput(String? value) {
    if (value == null || value.isEmpty) {
      return "Tidak boleh kosong";
    } else if (textType == TextType.email &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)) {
      return "Email tidak valid";
    }
    return null;
  }
}
