import 'dart:async';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart' as mui;

import 'abstract_base_textfield.dart';

abstract class BaseDropdownField<T> extends BaseTextField {
  final FutureOr<List<T>> Function(String, LoadProps?) items;
  final String Function(T)? itemAsString;
  final bool Function(T, T)? compareFn;
  final Widget Function(BuildContext, T, bool, bool)? itemBuilder;
  final bool showSearchBox;
  final String searchHintText;

  const BaseDropdownField({
    super.key,
    super.labelText,
    required super.hintText,
    super.isEnable,
    super.isLabel,
    super.textInputAction,
    super.focusNode,
    super.errorText,
    required this.items,
    this.itemAsString,
    this.compareFn,
    this.itemBuilder,
    this.showSearchBox = true,
    this.searchHintText = "Cari data...",
  });

  /// Tambahkan ke `localizationsDelegates` MaterialApp/GetMaterialApp agar
  /// widget material_ui di dalam dropdown menemukan MaterialLocalizations.
  static List<LocalizationsDelegate<dynamic>> get localizationsDelegates =>
      mui.GlobalMaterialLocalizations.delegates;

  BasePopupProps<T> buildPopupProps();

  /// dropdown_search 8.x memakai widget dari `material_ui` (bukan
  /// `package:flutter/material.dart`), sehingga InkWell-nya mencari ancestor
  /// `mui.Material`. Tanpa pembungkus ini field gagal dengan
  /// "No Material widget found".
  Widget wrapWithDependencyMaterial(Widget child) =>
      mui.Material(type: mui.MaterialType.transparency, child: child);

  bool compareItems(T first, T second) =>
      compareFn?.call(first, second) ?? first == second;

  DropDownDecoratorProps buildDecoratorProps() => DropDownDecoratorProps(
    // The dependency uses material_ui decoration types, not Flutter's types.
    decoration:
        (const DropDownDecoratorProps().decoration ??
                const TextFieldProps().decoration)
            .copyWith(
              hintText: hintText,
              labelText: isLabel ? labelText : null,
              errorText: errorText,
            ),
  );

  TextFieldProps buildSearchFieldProps() => TextFieldProps(
    focusNode: focusNode,
    textInputAction: textInputAction,
    decoration: const TextFieldProps().decoration.copyWith(
      hintText: searchHintText,
    ),
  );

  Widget buildDefaultItem(
    BuildContext context,
    T item,
    bool isDisabled,
    bool isSelected,
  ) => Padding(
    padding: const EdgeInsets.all(8),
    child: Text(
      itemAsString?.call(item) ?? item.toString(),
      style: Theme.of(context).textTheme.bodyMedium,
    ),
  );

  DropdownSuffixProps buildSuffixProps() => const DropdownSuffixProps(
    clearButtonProps: ClearButtonProps(
      isVisible: true,
      icon: Icon(Icons.clear, size: 18),
      tooltip: 'Clear Value',
    ),
    dropdownButtonProps: DropdownButtonProps(
      iconClosed: Icon(Icons.keyboard_arrow_down),
      iconOpened: Icon(Icons.keyboard_arrow_up),
    ),
  );
}
