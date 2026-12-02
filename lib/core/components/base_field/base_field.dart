import 'dart:async';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

import 'dropdown_multi.dart';
import 'dropdown_single.dart';
import 'enum_base_field.dart';
import 'filter_dropdown.dart';
import 'text_input.dart';

class BaseField {
  static Widget text({
    Key? key,
    String? labelText,
    int maxLines = 1,
    TextEditingController? controller,
    required String hintText,
    void Function()? onPressed,
    bool isEnable = true,
    bool isHide = false,
    bool isLabel = false,
    TextInputAction textInputAction = TextInputAction.next,
    FocusNode? focusNode,
    TextType textType = TextType.text,
    bool dismissKeyboardOnTapOutside = false,
    String? errorText,
    FormFieldValidator<String>? validator,
    ValueChanged<String>? onChanged,
    Widget? prefixIcon,
    Iterable<String>? autofillHints,
    ValueChanged<String>? onFieldSubmitted,
    bool? autocorrect,
    bool? enableSuggestions,
    InputDecoration? decoration,
    TextStyle? style,
  }) {
    return TextInputField(
      key: key,
      labelText: labelText,
      maxLines: maxLines,
      controller: controller,
      hintText: hintText,
      onPressed: onPressed,
      textType: textType,
      isEnable: isEnable,
      isHide: isHide,
      isLabel: isLabel,
      textInputAction: textInputAction,
      focusNode: focusNode,
      dismissKeyboardOnTapOutside: dismissKeyboardOnTapOutside,
      errorText: errorText,
      validator: validator,
      onChanged: onChanged,
      prefixIcon: prefixIcon,
      autofillHints: autofillHints,
      onFieldSubmitted: onFieldSubmitted,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      decoration: decoration,
      style: style,
    );
  }

  static Widget dropdown<T>({
    Key? key,
    String? labelText,
    required String hintText,
    required FutureOr<List<T>> Function(String, LoadProps?) items,
    T? selectedItem,
    FormFieldValidator<T>? validator,
    void Function(T?)? onChanged,
    bool isEnable = true,
    bool isLabel = false,
    TextInputAction? textInputAction = TextInputAction.next,
    FocusNode? focusNode,
    String? errorText,
    String Function(T)? itemAsString,
    bool Function(T, T)? compareFn,
    Widget Function(BuildContext, T, bool, bool)? itemBuilder,
    bool showSearchBox = true,
    String searchHintText = "Cari data...",
  }) {
    return SingleDropdownField<T>(
      key: key,
      labelText: labelText,
      hintText: hintText,
      items: items,
      selectedItem: selectedItem,
      validator: validator,
      onChanged: onChanged,
      isEnable: isEnable,
      isLabel: isLabel,
      textInputAction: textInputAction,
      focusNode: focusNode,
      errorText: errorText,
      itemAsString: itemAsString,
      compareFn: compareFn,
      itemBuilder: itemBuilder,
      showSearchBox: showSearchBox,
      searchHintText: searchHintText,
    );
  }

  static Widget filterDropdown<T extends Object>({
    Key? key,
    required String labelText,
    required String hintText,
    required List<T> items,
    T? selectedItem,
    String Function(T)? itemAsString,
    ValueChanged<T?>? onChanged,
    bool isEnable = true,
    String? errorText,
    Color? hintColor,
  }) {
    return FilterDropdownField<T>(
      key: key,
      labelText: labelText,
      hintText: hintText,
      items: items,
      selectedItem: selectedItem,
      itemAsString: itemAsString,
      onChanged: onChanged,
      isEnable: isEnable,
      errorText: errorText,
      hintColor: hintColor,
    );
  }

  // Factory untuk multi selection dropdown
  static Widget dropdownMulti<T>({
    Key? key,
    String? labelText,
    required String hintText,
    required FutureOr<List<T>> Function(String, LoadProps?) items,
    List<T>? selectedItems,
    void Function(List<T>)? onChanged,
    bool isEnable = true,
    bool isLabel = false,
    TextInputAction? textInputAction = TextInputAction.next,
    FocusNode? focusNode,
    String? errorText,
    String Function(T)? itemAsString,
    bool Function(T, T)? compareFn,
    Widget Function(BuildContext, T, bool, bool)? itemBuilder,
    Widget Function(BuildContext, List<T>)? selectedItemsBuilder,
    String? Function(List<T>?)? validationMultiSelection,
    bool showSearchBox = true,
    String searchHintText = "Cari data...",
  }) {
    return MultiDropdownField<T>(
      key: key,
      labelText: labelText,
      hintText: hintText,
      items: items,
      selectedItems: selectedItems,
      onChanged: onChanged,
      isEnable: isEnable,
      isLabel: isLabel,
      textInputAction: textInputAction,
      focusNode: focusNode,
      errorText: errorText,
      itemAsString: itemAsString,
      compareFn: compareFn,
      itemBuilder: itemBuilder,
      selectedItemsBuilder: selectedItemsBuilder,
      validationMultiSelection: validationMultiSelection,
      showSearchBox: showSearchBox,
      searchHintText: searchHintText,
    );
  }
}
