import 'package:flutter/material.dart';

import '../constants/color_constant.dart';

/// Layout only: the caller owns draft values, applying, and dismissal.
class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({
    super.key,
    required this.filters,
    required this.onReset,
    required this.onApply,
    this.title = 'Filter',
    this.resetLabel = 'Reset',
    this.applyLabel = 'Terapkan',
    this.closeLabel = 'Tutup filter',
    this.titleColor,
  });

  final List<Widget> filters;
  final VoidCallback onReset;
  final VoidCallback? onApply;
  final String title;
  final String resetLabel;
  final String applyLabel;
  final String closeLabel;
  final Color? titleColor;

  /// Uses the caller's theme and returns null when the sheet is dismissed.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: ColorConstant.alternative2.withValues(alpha: .5),
    constraints: const BoxConstraints(maxWidth: 640),
    builder: builder,
  );

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      color: ColorConstant.alternative2,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    );
    final apply = FilledButton(
      key: const ValueKey('filter-apply'),
      onPressed: onApply,
      style: FilledButton.styleFrom(
        backgroundColor: ColorConstant.primary,
        foregroundColor: ColorConstant.white,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        textStyle: textStyle,
      ),
      child: Text(applyLabel, textAlign: TextAlign.center),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: ColorConstant.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ColorConstant.alternative2.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const SizedBox(width: 40, height: 4),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton(
                                key: const ValueKey('filter-reset'),
                                onPressed: onReset,
                                style: TextButton.styleFrom(
                                  foregroundColor: ColorConstant.dangerous,
                                  minimumSize: const Size(48, 48),
                                  padding: EdgeInsets.zero,
                                  textStyle: textStyle,
                                ),
                                child: Text(resetLabel),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 2,
                            child: Center(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: textStyle.copyWith(
                                    fontSize: 20,
                                    color: titleColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: IconButton(
                                key: const ValueKey('filter-close'),
                                tooltip: closeLabel,
                                onPressed: () => Navigator.of(context).pop(),
                                color: ColorConstant.alternative2,
                                icon: const Icon(Icons.close, size: 28),
                              ),
                            ),
                          ),
                        ],
                      ),
                      for (final filter in filters) ...[
                        const SizedBox(height: 20),
                        filter,
                      ],
                      const SizedBox(height: 24),
                      apply,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
