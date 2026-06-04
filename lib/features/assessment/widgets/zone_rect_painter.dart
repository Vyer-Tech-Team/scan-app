import 'package:flutter/material.dart';
import 'package:assessment_scanner/features/assessment/models/assessment_template.dart';

class ZoneRectPainter extends CustomPainter {
  final List<TemplateZone> zones;
  final String? selectedZoneId;
  final Size imageSize;

  ZoneRectPainter({
    required this.zones,
    this.selectedZoneId,
    required this.imageSize,
  });

  Color _colorForZoneType(ZoneType type) {
    switch (type) {
      case ZoneType.header:
        return Colors.blue;
      case ZoneType.mcq:
        return Colors.green;
      case ZoneType.shortAnswer:
        return Colors.orange;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    for (final zone in zones) {
      final isSelected = zone.id == selectedZoneId;
      final color = _colorForZoneType(zone.type);

      final rect = Rect.fromLTWH(
        zone.rect.left * scaleX,
        zone.rect.top * scaleY,
        zone.rect.width * scaleX,
        zone.rect.height * scaleY,
      );

      // Fill
      final fillPaint = Paint()
        ..color = color.withValues(alpha: isSelected ? 0.25 : 0.12)
        ..style = PaintingStyle.fill;
      canvas.drawRect(rect, fillPaint);

      // Border
      final borderPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 3.0 : 1.5;
      canvas.drawRect(rect, borderPaint);

      // Label
      final labelStyle = TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.bold,
        backgroundColor: Colors.white.withValues(alpha: 0.7),
      );
      final textSpan = TextSpan(text: zone.label, style: labelStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width);

      textPainter.paint(
        canvas,
        Offset(rect.left + 4, rect.top + 4),
      );
    }
  }

  @override
  bool shouldRepaint(ZoneRectPainter oldDelegate) {
    return oldDelegate.zones != zones ||
        oldDelegate.selectedZoneId != selectedZoneId ||
        oldDelegate.imageSize != imageSize;
  }
}
