import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

import 'abstract_base_dropdown.dart';

class SingleDropdownField<T> extends BaseDropdownField<T> {
  final T? selectedItem;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;

  const SingleDropdownField({
    super.key,
    super.labelText,
    required super.hintText,
    super.isEnable,
    super.isLabel,
    super.textInputAction,
    super.focusNode,
    super.errorText,
    required super.items,
    this.selectedItem,
    this.onChanged,
    this.validator,
    super.itemAsString,
    super.compareFn,
    super.itemBuilder,
    super.showSearchBox,
    super.searchHintText,
  });

  @override
  Widget buildField(BuildContext context) => wrapWithDependencyMaterial(
    DropdownSearch<T>(
      enabled: isEnable,
      selectedItem: selectedItem,
      onSelected: onChanged,
      items: items,
      itemAsString: itemAsString,
      compareFn: compareItems,
      popupProps: buildPopupProps(),
      suffixProps: buildSuffixProps(),
      decoratorProps: buildDecoratorProps(),
      validator:
          validator ?? (value) => value == null ? 'Tidak boleh kosong' : null,
    ),
  );

  @override
  PopupProps<T> buildPopupProps() => PopupProps.menu(
    fit: FlexFit.loose,
    showSearchBox: showSearchBox,
    searchFieldProps: buildSearchFieldProps(),
    itemBuilder: itemBuilder ?? buildDefaultItem,
  );
}
