import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Button Variants
enum ButtonVariant {
  filled, // Nền đặc
  outlined, // Có viền, nền trong suốt
  text, // Chỉ chữ, không nền không viền
}

/// Custom Button theo template bookings
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final bool isLoading;
  final bool isOutlined; // Giữ lại cũ
  final ButtonVariant? variant; // Thêm mới, optional

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.isLoading = false,
    this.isOutlined = false, // Giữ nguyên
    this.variant, // Thêm mới, không bắt buộc
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ưu tiên variant mới, nếu không có thì dùng isOutlined cũ
    final actualVariant =
        variant ?? (isOutlined ? ButtonVariant.outlined : ButtonVariant.filled);

    final btnColor = backgroundColor ?? AppTheme.primaryColor;
    final btnTextColor = textColor ??
        (actualVariant == ButtonVariant.filled ? Colors.white : btnColor);

    switch (actualVariant) {
      case ButtonVariant.outlined:
        return SizedBox(
          width: width ?? double.infinity,
          height: height ?? 48,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: btnColor,
              side: BorderSide(color: btnColor, width: 2),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: _buildButtonChild(btnColor),
          ),
        );

      case ButtonVariant.text:
        return SizedBox(
          width: width ?? double.infinity,
          height: height ?? 48,
          child: TextButton(
            onPressed: isLoading ? null : onPressed,
            style: TextButton.styleFrom(
              foregroundColor: btnColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: _buildButtonChild(btnColor),
          ),
        );

      case ButtonVariant.filled:
      default:
        return SizedBox(
          width: width ?? double.infinity,
          height: height ?? 48,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: btnColor,
              foregroundColor: btnTextColor,
              elevation: 5,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: _buildButtonChild(btnTextColor),
          ),
        );
    }
  }

  Widget _buildButtonChild(Color color) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(color),
          strokeWidth: 2,
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

/// Small Button
class CustomSmallButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomSmallButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: backgroundColor ?? AppTheme.primaryLight,
        foregroundColor: textColor ?? AppTheme.primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
