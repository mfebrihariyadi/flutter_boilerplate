import 'package:flutter/material.dart';

import '../../constants/color_constant.dart';

/// A local, optional selection whose value is owned by the caller.
class FilterDropdownField<T extends Object> extends StatelessWidget {
  const FilterDropdownField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.items,
    this.selectedItem,
    this.itemAsString,
    this.onChanged,
    this.isEnable = true,
    this.errorText,
    this.hintColor,
  });

  final String labelText;
  final String hintText;
  final List<T> items;
  final T? selectedItem;
  final String Function(T)? itemAsString;
  final ValueChanged<T?>? onChanged;
  final bool isEnable;
  final String? errorText;
  final Color? hintColor;

  @override
  Widget build(BuildContext context) {
    final enabled = isEnable && onChanged != null;
    final muted = Color.alphaBlend(
      ColorConstant.alternative2.withValues(alpha: .65),
      ColorConstant.grey,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: ColorConstant.border),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          labelText,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: labelText,
          child: InputDecorator(
            isEmpty: selectedItem == null,
            decoration: InputDecoration(
              enabled: enabled,
              filled: true,
              fillColor: ColorConstant.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: border,
              enabledBorder: border,
              disabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: ColorConstant.primary),
              ),
              errorBorder: border.copyWith(
                borderSide: BorderSide(color: ColorConstant.dangerous),
              ),
              errorText: errorText,
              errorMaxLines: 4,
              errorStyle: TextStyle(color: ColorConstant.dangerous),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<T>(
                        value: selectedItem,
                        isExpanded: true,
                        itemHeight: null,
                        dropdownColor: ColorConstant.white,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        iconEnabledColor: ColorConstant.primary,
                        iconDisabledColor: ColorConstant.grey,
                        style: TextStyle(
                          color: enabled
                              ? ColorConstant.text
                              : ColorConstant.grey,
                          fontSize: 14,
                        ),
                        hint: Text(
                          hintText,
                          style: TextStyle(
                            color: enabled
                                ? hintColor ?? muted
                                : ColorConstant.grey,
                          ),
                        ),
                        items: [
                          for (final item in items)
                            DropdownMenuItem<T>(
                              value: item,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Text(
                                      itemAsString?.call(item) ??
                                          item.toString(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                        onChanged: enabled ? onChanged : null,
                      ),
                    ),
                  ),
                ),
                if (selectedItem != null)
                  IconButton(
                    tooltip: 'Hapus pilihan',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    color: ColorConstant.grey,
                    disabledColor: ColorConstant.grey,
                    onPressed: enabled ? () => onChanged!(null) : null,
                    icon: const Icon(Icons.clear, size: 20),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
