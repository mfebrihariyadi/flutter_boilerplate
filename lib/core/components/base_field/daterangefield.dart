import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DateRangeField extends StatelessWidget {
  final Rxn<DateTimeRange> controller;
  final String hintText;
  final String Function(DateTime)? dateFormatter;
  final ValueChanged<DateTimeRange?>? onChanged;

  const DateRangeField({
    super.key,
    required this.controller,
    this.hintText = 'Pilih Periode',
    this.dateFormatter,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final range = controller.value;
      final format =
          dateFormatter ?? MaterialLocalizations.of(context).formatMediumDate;
      return InputDecorator(
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          suffixIcon: range == null
              ? const Icon(Icons.calendar_today)
              : IconButton(
                  tooltip: 'Hapus periode',
                  onPressed: () {
                    controller.value = null;
                    onChanged?.call(null);
                  },
                  icon: const Icon(Icons.clear),
                ),
        ),
        child: InkWell(
          onTap: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2000),
              lastDate: DateTime(3000),
              initialDateRange: range,
            );
            if (!context.mounted || picked == null) return;
            controller.value = picked;
            onChanged?.call(picked);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              range == null
                  ? hintText
                  : '${format(range.start)} - ${format(range.end)}',
            ),
          ),
        ),
      );
    });
  }
}
