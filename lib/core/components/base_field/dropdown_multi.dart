import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

import 'abstract_base_dropdown.dart';

class MultiDropdownField<T> extends BaseDropdownField<T> {
  final List<T>? selectedItems;
  final void Function(List<T>)? onChanged;
  final Widget Function(BuildContext, List<T>)? selectedItemsBuilder;
  final String? Function(List<T>?)? validationMultiSelection;

  const MultiDropdownField({
    super.key,
    super.labelText,
    required super.hintText,
    super.isEnable,
    super.isLabel,
    super.textInputAction,
    super.focusNode,
    super.errorText,
    required super.items,
    this.selectedItems,
    this.onChanged,
    super.itemAsString,
    super.compareFn,
    super.itemBuilder,
    super.showSearchBox,
    super.searchHintText,
    this.selectedItemsBuilder,
    this.validationMultiSelection,
  });

  @override
  Widget buildField(BuildContext context) => wrapWithDependencyMaterial(
    DropdownSearch<T>.multiSelection(
      enabled: isEnable,
      selectedItems: selectedItems ?? [],
      onSelected: onChanged,
      items: items,
      itemAsString: itemAsString,
      compareFn: compareItems,
      popupProps: buildPopupProps(),
      suffixProps: buildSuffixProps(),
      decoratorProps: buildDecoratorProps(),
      dropdownBuilder: selectedItemsBuilder,
      validator: validationMultiSelection ?? _defaultValidator,
    ),
  );

  String? _defaultValidator(List<T>? values) =>
      values == null || values.isEmpty ? 'Pilih minimal satu item' : null;

  @override
  MultiSelectionPopupProps<T> buildPopupProps() =>
      MultiSelectionPopupProps.menu(
        fit: FlexFit.loose,
        showSearchBox: showSearchBox,
        searchFieldProps: buildSearchFieldProps(),
        itemBuilder: itemBuilder ?? buildDefaultItem,
      );
}
