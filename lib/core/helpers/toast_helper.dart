import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

enum ToastType { success, error, info }

class ToastHelper {
  ToastHelper._();

  static ToastificationItem? _currentToast;

  static ToastificationItem? show({
    required String message,
    String? title,
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty) {
      return null;
    }

    final trimmedTitle = title?.trim();
    final formattedMessage = trimmedTitle == null || trimmedTitle.isEmpty
        ? trimmedMessage
        : '$trimmedTitle: $trimmedMessage';

    final previousToast = _currentToast;
    if (previousToast != null) {
      toastification.dismiss(previousToast, showRemoveAnimation: false);
    }

    final toast = toastification.show(
      title: Text(formattedMessage, style: const TextStyle(fontSize: 14)),
      type: switch (type) {
        ToastType.success => ToastificationType.success,
        ToastType.error => ToastificationType.error,
        ToastType.info => ToastificationType.info,
      },
      style: ToastificationStyle.simple,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: duration,
      backgroundColor: _backgroundColor(type),
      foregroundColor: Colors.white,
      closeButton: const ToastCloseButton(showType: CloseButtonShowType.none),
      dragToClose: false,
      pauseOnHover: false,
    );
    _currentToast = toast;

    // Toastification inserts items after the frame, including superseded ones.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_currentToast != toast) {
        toastification.dismiss(toast, showRemoveAnimation: false);
      }
    });

    return toast;
  }

  static ToastificationItem? showSuccess(
    String message, {
    String title = 'Success',
  }) {
    return show(message: message, title: title, type: ToastType.success);
  }

  static ToastificationItem? showError(
    String message, {
    String title = 'Error',
  }) {
    return show(message: message, title: title, type: ToastType.error);
  }

  static ToastificationItem? showInfo(String message, {String title = 'Info'}) {
    return show(message: message, title: title, type: ToastType.info);
  }

  static Color _backgroundColor(ToastType type) {
    switch (type) {
      case ToastType.success:
        return Colors.green;
      case ToastType.error:
        return Colors.redAccent;
      case ToastType.info:
        return Colors.blueGrey;
    }
  }
}
