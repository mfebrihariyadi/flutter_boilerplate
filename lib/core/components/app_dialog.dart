import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_constant.dart';

class AppDialog {
  AppDialog._();

  /// Mengembalikan true saat dikonfirmasi, false saat dibatalkan, atau null
  /// saat ditutup lewat tombol back. Jalankan aksi bisnis setelah await.
  static Future<bool?> show({
    Widget? icon,
    required String title,
    String? message,
    Widget? content,
    String cancelText = 'Batal',
    String confirmText = 'Oke',
    bool confirmOnly = false,
    bool isDestructive = false,
  }) {
    return Get.dialog<bool>(
      Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          return AlertDialog(
            scrollable: true,
            constraints: const BoxConstraints(maxWidth: 560),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppConstant.defaultRadius * 2,
              ),
            ),
            icon: icon,
            iconColor: isDestructive ? scheme.error : scheme.primary,
            title: Text(title, textAlign: TextAlign.center),
            titleTextStyle: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: scheme.onSurface,
            ),
            content:
                content ??
                (message == null
                    ? null
                    : Text(message, textAlign: TextAlign.center)),
            contentTextStyle: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            actionsPadding: const EdgeInsets.all(AppConstant.defaultPadding),
            actionsOverflowButtonSpacing: 8,
            actions: [
              if (!confirmOnly)
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(cancelText, textAlign: TextAlign.center),
                ),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 48),
                  backgroundColor: isDestructive
                      ? scheme.error
                      : scheme.primary,
                  foregroundColor: isDestructive
                      ? scheme.onError
                      : scheme.onPrimary,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirmText, textAlign: TextAlign.center),
              ),
            ],
          );
        },
      ),
      barrierDismissible: false,
    );
  }

  static Future<bool?> confirmDelete({required String itemName}) => show(
    icon: const Icon(Icons.delete_rounded, size: 60),
    title: 'Hapus',
    message: 'Apakah Anda yakin ingin menghapus $itemName ini?',
    confirmText: 'Hapus',
    isDestructive: true,
  );
}
