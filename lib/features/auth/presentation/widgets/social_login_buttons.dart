import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../../../core/constants/app_strings.dart';

class SocialLoginButtons extends StatelessWidget {
  final VoidCallback onGooglePressed;
  final VoidCallback onApplePressed;
  final bool isLoading;

  const SocialLoginButtons({
    super.key,
    required this.onGooglePressed,
    required this.onApplePressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final showApple = kIsWeb || Platform.isIOS || Platform.isMacOS;

    return Column(
      children: [
        _SocialButton(
          onPressed: isLoading ? null : onGooglePressed,
          icon: _GoogleIcon(),
          label: AppStrings.signInWithGoogle,
        ),
        if (showApple) ...[
          const SizedBox(height: 12),
          _SocialButton(
            onPressed: isLoading ? null : onApplePressed,
            icon: const Icon(Icons.apple, size: 24),
            label: AppStrings.signInWithApple,
            isApple: true,
          ),
        ],
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final String label;
  final bool isApple;

  const _SocialButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    this.isApple = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: isApple ? Colors.black : colorScheme.surface,
          foregroundColor: isApple ? Colors.white : colorScheme.onSurface,
          side: BorderSide(
            color: isApple ? Colors.black : colorScheme.outline,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(
        painter: _GoogleLogoPainter(),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    // Google G colors
    final Paint bluePaint = Paint()..color = const Color(0xFF4285F4);
    final Paint greenPaint = Paint()..color = const Color(0xFF34A853);
    final Paint yellowPaint = Paint()..color = const Color(0xFFFBBC05);
    final Paint redPaint = Paint()..color = const Color(0xFFEA4335);

    final center = Offset(width / 2, height / 2);
    final radius = width / 2;

    // Draw blue arc (top-right)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -0.5,
      1.2,
      true,
      bluePaint,
    );

    // Draw green arc (bottom-right)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0.7,
      1.0,
      true,
      greenPaint,
    );

    // Draw yellow arc (bottom-left)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      1.7,
      1.0,
      true,
      yellowPaint,
    );

    // Draw red arc (top-left)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      2.7,
      1.0,
      true,
      redPaint,
    );

    // Draw white center
    canvas.drawCircle(
      center,
      radius * 0.55,
      Paint()..color = Colors.white,
    );

    // Draw the horizontal bar
    canvas.drawRect(
      Rect.fromLTWH(
        width * 0.5,
        height * 0.35,
        width * 0.45,
        height * 0.3,
      ),
      bluePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
