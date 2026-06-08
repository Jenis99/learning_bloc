import 'package:flutter/material.dart';

/// A premium custom-painted sparkline chart.
/// Plots historical data points and paints an accent color line with an optional smooth gradient area.
class PriceSparkline extends StatelessWidget {
  final List<double> data;
  final bool isPositive;
  final bool fillGradient;

  const PriceSparkline({
    super.key,
    required this.data,
    required this.isPositive,
    this.fillGradient = false,
  });

  @override
  Widget build(BuildContext context) {
    if (data.length < 2) {
      return const Center(
        child: Text(
          'Waiting for ticks...',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
        ),
      );
    }

    final lineColor = isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return CustomPaint(
      painter: _SparklinePainter(
        data: data,
        color: lineColor,
        fillGradient: fillGradient,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool fillGradient;

  _SparklinePainter({
    required this.data,
    required this.color,
    required this.fillGradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double minVal = data.reduce((a, b) => a < b ? a : b);
    final double maxVal = data.reduce((a, b) => a > b ? a : b);
    final double range = maxVal - minVal == 0 ? 1.0 : maxVal - minVal;

    final double width = size.width;
    final double height = size.height;
    
    // X distance between consecutive nodes
    final double dx = width / (data.length - 1);

    final Path path = Path();
    for (int i = 0; i < data.length; i++) {
      final double x = i * dx;
      
      // Map Y coordinates: high value is near top (0), low value is near bottom (height)
      // We also leave 5% padding at the top and bottom to prevent clipping of line strokes
      final double padding = height * 0.05;
      final double drawHeight = height - (padding * 2);
      final double normalizedY = padding + drawHeight - ((data[i] - minVal) / range * drawHeight);
      
      if (i == 0) {
        path.moveTo(x, normalizedY);
      } else {
        path.lineTo(x, normalizedY);
      }
    }

    // Paint configuration for the stroke outline
    final Paint linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Optional gradient fill below line
    if (fillGradient) {
      final Path fillPath = Path.from(path)
        ..lineTo(width, height)
        ..lineTo(0, height)
        ..close();

      final Paint fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, width, height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, fillPaint);
    }

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.color != color;
  }
}
