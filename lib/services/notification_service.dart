import 'package:flutter/material.dart';

enum NotificationType { success, error, warning, info }

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // Global key for accessing scaffold messenger
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  // Show dynamic notification with custom styling
  void showNotification({
    required String message,
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool showCloseButton = true,
  }) {
    final scaffoldMessenger = scaffoldMessengerKey.currentState;
    if (scaffoldMessenger == null) return;

    // Clear any existing snackbars
    scaffoldMessenger.clearSnackBars();

    final snackBar = SnackBar(
      content: Row(
        children: [
          _getIcon(type),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (showCloseButton)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 18),
              onPressed: () => scaffoldMessenger.hideCurrentSnackBar(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
      backgroundColor: _getBackgroundColor(type),
      duration: duration,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      action:
          actionLabel != null && onActionPressed != null
              ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onActionPressed,
              )
              : null,
    );

    scaffoldMessenger.showSnackBar(snackBar);
  }

  // Convenience methods for different notification types
  void showSuccess(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    showNotification(
      message: message,
      type: NotificationType.success,
      duration: duration ?? const Duration(seconds: 3),
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  void showError(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    showNotification(
      message: message,
      type: NotificationType.error,
      duration: duration ?? const Duration(seconds: 4),
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  void showWarning(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    showNotification(
      message: message,
      type: NotificationType.warning,
      duration: duration ?? const Duration(seconds: 3),
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  void showInfo(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onActionPressed,
  }) {
    showNotification(
      message: message,
      type: NotificationType.info,
      duration: duration ?? const Duration(seconds: 3),
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
    );
  }

  // Show loading notification that can be dismissed programmatically
  void showLoading(String message) {
    showNotification(
      message: message,
      type: NotificationType.info,
      duration: const Duration(days: 1), // Long duration
      showCloseButton: false,
    );
  }

  // Hide current notification
  void hideNotification() {
    scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  }

  // Clear all notifications
  void clearNotifications() {
    scaffoldMessengerKey.currentState?.clearSnackBars();
  }

  Widget _getIcon(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return const Icon(Icons.check_circle, color: Colors.white, size: 20);
      case NotificationType.error:
        return const Icon(Icons.error, color: Colors.white, size: 20);
      case NotificationType.warning:
        return const Icon(Icons.warning, color: Colors.white, size: 20);
      case NotificationType.info:
        return const Icon(Icons.info, color: Colors.white, size: 20);
    }
  }

  Color _getBackgroundColor(NotificationType type) {
    switch (type) {
      case NotificationType.success:
        return const Color(0xFF10B981); // Green
      case NotificationType.error:
        return const Color(0xFFEF4444); // Red
      case NotificationType.warning:
        return const Color(0xFFF59E0B); // Orange
      case NotificationType.info:
        return const Color(0xFF3B82F6); // Blue
    }
  }
}
