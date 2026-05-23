import 'package:flutter/material.dart';

/// Reusable Field Widget
Widget customField({
  required TextEditingController controller,
  required String hint,
  required IconData icon,
  bool isPassword = false,
  bool showEye = false,
  VoidCallback? onEyeTap,
  bool obscureText = false,
}) {
  return Column(
    children: [
      Row(
        children: [
          Icon(icon, color: Colors.grey.shade500, size: 20),
          const SizedBox(width: 12),

          Container(
            height: 30,
            width: 1,
            color: Colors.black.withValues(alpha: 0.3),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              cursorColor: Colors.white,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                hintText: hint,
                fillColor: Colors.transparent,
                hintStyle: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 16,
                ),
                border: InputBorder.none,
                suffixIcon: showEye
                    ? GestureDetector(
                        onTap: onEyeTap,
                        child: Icon(
                          obscureText
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey.shade300,
                          size: 20,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),

      Divider(
        thickness: 2,
        height: 1,
        color: Colors.black.withValues(alpha: 0.3),
      ),

      const SizedBox(height: 8),
    ],
  );
}
