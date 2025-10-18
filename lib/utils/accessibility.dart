import 'package:flutter/material.dart';

/// Accessibility utilities for semantic labeling and better UX
class A11y {
  /// Create a semantic button with proper sizing and contrast
  static Widget semanticButton({
    required String label,
    required VoidCallback onPressed,
    required BuildContext context,
    IconData? icon,
    bool isLoading = false,
  }) {
    return Semantics(
      button: true,
      enabled: !isLoading,
      label: label,
      onTap: isLoading ? null : onPressed,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48), // WCAG AA minimum touch target
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }

  /// Create accessible text field
  static Widget accessibleTextField({
    required String label,
    required TextEditingController controller,
    required BuildContext context,
    String? hint,
    String? error,
    int? maxLines,
  }) {
    return Semantics(
      textField: true,
      label: label,
      child: TextField(
        controller: controller,
        maxLines: maxLines ?? 1,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: error,
          helperMaxLines: 2,
          helperStyle: TextStyle(
            color: error != null ? Colors.red : Colors.grey,
            fontSize: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  /// Create accessible icon with label
  static Widget accessibleIcon({
    required IconData icon,
    required String label,
    required BuildContext context,
    Color? color,
    double size = 24,
  }) {
    return Semantics(
      label: label,
      image: true,
      child: Icon(
        icon,
        semanticLabel: label,
        color: color,
        size: size,
      ),
    );
  }

  /// High contrast text for better readability
  static TextStyle highContrastText(
    BuildContext context, {
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: isDark ? Colors.white : Colors.black87,
      height: 1.4, // Better line height for readability
    );
  }
}
