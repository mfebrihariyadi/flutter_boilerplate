import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static Future<ShareResult> shareText(
    BuildContext context, {
    required String text,
    String? title,
    String? subject,
  }) {
    if (!context.mounted) {
      throw StateError('Share context is no longer mounted.');
    }
    final content = text.trim();
    if (content.isEmpty) {
      throw ArgumentError.value(text, 'text', 'Cannot be empty.');
    }
    final box = context.findRenderObject();
    // iPad requires an anchor for the native share popover.
    final origin = box is RenderBox && box.hasSize && !box.size.isEmpty
        ? box.localToGlobal(Offset.zero) & box.size
        : Rect.fromCenter(
            center: MediaQuery.sizeOf(context).center(Offset.zero),
            width: 1,
            height: 1,
          );
    return SharePlus.instance.share(
      ShareParams(
        text: content,
        title: title,
        subject: subject,
        sharePositionOrigin: origin,
      ),
    );
  }
}
