import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/utils/helpers.dart';

class CustomMarkerIcon {
  static Future<BitmapDescriptor> fromIconData({
    required IconData iconData,
    required Color color,
    double size = 100,
  }) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;

    // Draw pin shape
    final path = Path();
    path.addOval(Rect.fromCircle(
      center: Offset(size / 2, size / 2 - size * 0.1),
      radius: size * 0.35,
    ));
    path.moveTo(size / 2 - size * 0.15, size * 0.6);
    path.lineTo(size / 2, size - size * 0.1);
    path.lineTo(size / 2 + size * 0.15, size * 0.6);
    path.close();

    canvas.drawPath(path, paint);

    // Draw white background for icon
    canvas.drawCircle(
      Offset(size / 2, size / 2 - size * 0.1),
      size * 0.25,
      Paint()..color = Colors.white,
    );

    // Draw icon
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(iconData.codePoint),
      style: TextStyle(
        fontSize: size * 0.35,
        fontFamily: iconData.fontFamily,
        package: iconData.fontPackage,
        color: color,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2 - size * 0.1,
      ),
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    if (bytes == null) {
      return BitmapDescriptor.defaultMarker;
    }

    return BitmapDescriptor.bytes(bytes.buffer.asUint8List());
  }

  static Future<BitmapDescriptor> fromColor(
    String hexColor, {
    double size = 100,
  }) async {
    final color = Helpers.colorFromHex(hexColor);
    return fromIconData(
      iconData: Icons.place,
      color: color,
      size: size,
    );
  }

  static Future<BitmapDescriptor> visitedMarker({double size = 100}) async {
    return fromIconData(
      iconData: Icons.check_circle,
      color: const Color(0xFF10B981),
      size: size,
    );
  }

  static Future<BitmapDescriptor> requestMarker({double size = 100}) async {
    return fromIconData(
      iconData: Icons.bookmark,
      color: const Color(0xFFF59E0B),
      size: size,
    );
  }

  static Future<BitmapDescriptor> customMarker({double size = 100}) async {
    return fromIconData(
      iconData: Icons.place,
      color: const Color(0xFF6366F1),
      size: size,
    );
  }
}
