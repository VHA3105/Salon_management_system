import 'package:flutter/material.dart';

enum NotificationType {
  checkin,
  booking,
  payment,
  service,
  system,
  alert,
}

class NotificationModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final DateTime timestamp;
  final NotificationType type;
  final bool isRead;
  final Map<String, dynamic>? metadata;

  NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.timestamp,
    required this.type,
    this.isRead = false,
    this.metadata,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    IconData? icon,
    Color? color,
    DateTime? timestamp,
    NotificationType? type,
    bool? isRead,
    Map<String, dynamic>? metadata,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      metadata: metadata ?? this.metadata,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      icon: _iconFromString(json['icon'] ?? 'info'),
      color: _colorFromString(json['color'] ?? 'blue'),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      type: _typeFromStringStatic(json['type'] ?? 'system'),
      isRead: json['isRead'] ?? false,
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'icon': _iconToString(icon),
      'color': _colorToString(color),
      'timestamp': timestamp.toIso8601String(),
      'type': type.toString().split('.').last,
      'isRead': isRead,
      'metadata': metadata,
    };
  }

  static IconData _iconFromString(String icon) {
    switch (icon) {
      case 'login':
        return Icons.login;
      case 'calendar':
        return Icons.calendar_today;
      case 'payment':
        return Icons.payment;
      case 'design_services':
        return Icons.design_services;
      case 'alert':
        return Icons.warning_outlined;
      default:
        return Icons.info_outlined;
    }
  }

  static String _iconToString(IconData icon) {
    if (icon == Icons.login) return 'login';
    if (icon == Icons.calendar_today) return 'calendar';
    if (icon == Icons.payment) return 'payment';
    if (icon == Icons.design_services) return 'design_services';
    if (icon == Icons.warning_outlined) return 'alert';
    return 'info';
  }

  static Color _colorFromString(String color) {
    switch (color) {
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'orange':
        return Colors.orange;
      case 'red':
        return Colors.red;
      case 'purple':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  static String _colorToString(Color color) {
    if (color == Colors.green) return 'green';
    if (color == Colors.orange) return 'orange';
    if (color == Colors.red) return 'red';
    if (color == Colors.purple) return 'purple';
    return 'blue';
  }

  static NotificationType _typeFromStringStatic(String type) {
    switch (type) {
      case 'checkin':
        return NotificationType.checkin;
      case 'booking':
        return NotificationType.booking;
      case 'payment':
        return NotificationType.payment;
      case 'service':
        return NotificationType.service;
      case 'alert':
        return NotificationType.alert;
      default:
        return NotificationType.system;
    }
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }
}
