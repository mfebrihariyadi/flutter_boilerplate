import 'package:flutter/material.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, required this.message})
    : semanticsLabel = null,
      size = null,
      color = null,
      strokeWidth = 4;

  const AppLoading.compact({
    super.key,
    this.semanticsLabel,
    this.size,
    this.color,
    this.strokeWidth = 4,
  }) : assert(size == null || size > 0),
       assert(strokeWidth > 0),
       message = null;

  final String? message;
  final String? semanticsLabel;
  final double? size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final indicator = CircularProgressIndicator(
      semanticsLabel: semanticsLabel,
      color: color,
      strokeWidth: strokeWidth,
    );
    if (message case final text?) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      );
    }
    return size == null
        ? indicator
        : SizedBox(width: size, height: size, child: indicator);
  }
}
