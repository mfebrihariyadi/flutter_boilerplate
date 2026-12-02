import 'package:flutter/material.dart';

import '../constants/color_constant.dart';

class FilterStatusOption<T extends Object> {
  const FilterStatusOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// A controlled single selection. A null value represents All.
/// Content-sized pills wrap onto additional rows as needed.
class FilterStatusSelector<T extends Object> extends StatelessWidget {
  const FilterStatusSelector({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label = 'Status',
    this.allLabel = 'All',
    this.textColor,
  });

  final List<FilterStatusOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String label;
  final String allLabel;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final choices = <({T? value, String label})>[
      (value: null, label: allLabel),
      for (final option in options) (value: option.value, label: option.label),
    ];
    final style = (Theme.of(context).textTheme.labelLarge ?? const TextStyle())
        .copyWith(
          color: textColor ?? ColorConstant.alternative2,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: style),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final choice in choices)
              MergeSemantics(
                child: Semantics(
                  selected: value == choice.value,
                  child: OutlinedButton(
                    key: ValueKey(choice.value),
                    onPressed: onChanged == null
                        ? null
                        : () => onChanged!(choice.value),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: value == choice.value
                          ? ColorConstant.alternative2
                          : ColorConstant.white,
                      foregroundColor: value == choice.value
                          ? ColorConstant.white
                          : textColor ?? ColorConstant.alternative2,
                      disabledBackgroundColor: value == choice.value
                          ? ColorConstant.border
                          : ColorConstant.white,
                      disabledForegroundColor: ColorConstant.grey,
                      side: BorderSide(
                        color: value == choice.value
                            ? ColorConstant.alternative2
                            : ColorConstant.alternative2.withValues(alpha: .18),
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      textStyle: style,
                    ),
                    child: Text(choice.label, textAlign: TextAlign.center),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
