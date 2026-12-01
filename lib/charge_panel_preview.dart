import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'charge_panel_config.dart';

/// A draft preview only. The Android panel renders actual service snapshots.
class ChargePanelPreview extends StatelessWidget {
  const ChargePanelPreview({
    super.key,
    required this.layout,
    required this.profile,
    required this.text,
    this.temperatureAlert = false,
  });
  final String layout;
  final Map<String, Object> profile;
  final String Function(String) text;
  final bool temperatureAlert;
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 904 / 572,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: CustomPaint(
        painter: _PanelPainter(layout, Map.of(profile), text, temperatureAlert),
      ),
    ),
  );
}

class _PanelPainter extends CustomPainter {
  _PanelPainter(this.layout, this.p, this.t, this.temperatureAlert);
  final String layout;
  final Map<String, Object> p;
  final String Function(String) t;
  final bool temperatureAlert;
  double get multiplier =>
      double.tryParse(p['powerMultiplier']?.toString() ?? '') ?? 1;
  String get demoPower =>
      '${(38.6 * (multiplier.isFinite ? multiplier : 1)).toStringAsFixed(1)} W';
  String get powerLabel => t(
    p['smoothing'] == '5s'
        ? 'panel_power_smoothed5'
        : p['smoothing'] == '3s'
        ? 'panel_power_smoothed'
        : 'panel_power',
  );
  Color color(String key) {
    final value = p[key] as String;
    final hex = ChargePanelConfig.rgb.hasMatch(value.trim())
        ? value.trim()
        : ChargePanelConfig.defaults(layout)[key]! as String;
    return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
  }

  bool on(String key) => p[key] == true;
  double get scale => p['textSize'] == 'small'
      ? .85
      : p['textSize'] == 'large'
      ? 1.15
      : 1;
  void label(
    Canvas c,
    String value,
    Rect box,
    double size,
    Color col, {
    bool bold = false,
    bool center = false,
  }) {
    final painter = TextPainter(textDirection: TextDirection.ltr, maxLines: 1);
    var font = size * scale;
    do {
      painter.text = TextSpan(
        text: value,
        style: TextStyle(
          fontSize: font,
          color: col,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontFamily: 'sans-serif',
          height: 1.1,
        ),
      );
      painter.layout();
      if (painter.width <= box.width && painter.height <= box.height) break;
      font -= 1;
    } while (font > 8);
    painter.paint(
      c,
      Offset(
        box.left + (center ? (box.width - painter.width) / 2 : 0),
        box.top + (box.height - painter.height) / 2,
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(color('background'), BlendMode.src);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * .3, size.height),
      Paint()..color = Colors.black,
    );
    canvas.drawLine(
      Offset(size.width * .3, 0),
      Offset(size.width * .3, size.height),
      Paint()..color = Colors.white24,
    );
    canvas.save();
    final s = math.min(size.width * .7 / 600, size.height / 500);
    canvas.translate(
      size.width * .3 + (size.width * .7 - 600 * s) / 2,
      (size.height - 500 * s) / 2,
    );
    canvas.scale(s);
    final ink = color('background').computeLuminance() > .18
        ? const Color(0xFF191A21)
        : const Color(0xFFF8F8F2);
    final fields = ChargePanelConfig.visibleMetrics(layout, p);
    final warning = color('background').computeLuminance() > .18
        ? const Color(0xFF9C4E00)
        : const Color(0xFFFFB86C);
    if (temperatureAlert || on('showStatus')) {
      canvas.drawCircle(
        const Offset(29, 32),
        5,
        Paint()..color = temperatureAlert ? warning : color('levelColor'),
      );
      label(
        canvas,
        t(
          temperatureAlert ? 'panel_temperature_alert' : 'panel_state_charging',
        ),
        const Rect.fromLTWH(44, 12, 390, 40),
        24,
        temperatureAlert ? warning : ink,
      );
    }
    final ring = layout == 'ring' && on('showRing');
    if (fields.contains('level') && !ring) {
      label(
        canvas,
        '68%',
        const Rect.fromLTWH(460, 12, 114, 40),
        28,
        color('levelColor'),
        bold: true,
      );
    }
    if (ring) {
      const bounds = Rect.fromLTWH(26, 72, 148, 148);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = ink.withValues(alpha: .14);
      canvas.drawOval(bounds, paint);
      canvas.drawArc(
        bounds,
        -math.pi / 2,
        2 * math.pi * .68,
        false,
        paint..color = color('levelColor'),
      );
      label(
        canvas,
        '68%',
        const Rect.fromLTWH(34, 111, 132, 57),
        39,
        color('levelColor'),
        bold: true,
        center: true,
      );
      label(
        canvas,
        t('panel_metric_level'),
        const Rect.fromLTWH(34, 167, 132, 28),
        20,
        ink,
        center: true,
      );
    }
    if (fields.contains('power')) {
      final x = ring ? 207.0 : 26.0, width = ring ? 367.0 : 548.0;
      label(canvas, powerLabel, Rect.fromLTWH(x, 62, width, 32), 22, ink);
      label(
        canvas,
        demoPower,
        Rect.fromLTWH(x, 99, width, 116),
        ring
            ? 72
            : layout == 'classic'
            ? 108
            : 94,
        color('powerColor'),
        bold: true,
      );
    }
    if (on('showChart')) {
      for (final y in [230.0, 240.0, 250.0]) {
        canvas.drawLine(
          Offset(26, y),
          Offset(574, y),
          Paint()..color = ink.withValues(alpha: .14),
        );
      }
      const samples = [
        .18,
        .23,
        .4,
        .68,
        .65,
        .85,
        .88,
        .82,
        .71,
        .76,
        .73,
        .61,
        .65,
        .56,
        .59,
        .64,
        .62,
        .67,
      ];
      final path = Path();
      for (var i = 0; i < samples.length; i++) {
        final x = 26 + 548 * i / (samples.length - 1),
            y = 250 - samples[i] * 22;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color('chartColor')
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    final values = {
      'current': '9.48 A',
      'voltage': '4.07 V',
      'peak': '${(68.5 * multiplier).toStringAsFixed(1)} W',
      'average': '${(42.3 * multiplier).toStringAsFixed(1)} W',
      'temperature': temperatureAlert ? '46.2 °C' : '36.4 °C',
      'elapsed': '12:36',
      'eta': '24 ${t('panel_minutes')}',
    };
    final grid = fields
        .where(
          (name) => ['current', 'voltage', 'peak', 'average'].contains(name),
        )
        .toList();
    final footer = fields
        .where((name) => ['temperature', 'elapsed', 'eta'].contains(name))
        .toList();
    for (var i = 0; i < grid.length; i++) {
      final x = 26.0 + (i % 2) * 284, y = 262.0 + (i ~/ 2) * 80;
      label(
        canvas,
        t('panel_metric_${grid[i]}'),
        Rect.fromLTWH(x, y, 264, 30),
        27,
        ink,
      );
      label(
        canvas,
        values[grid[i]]!,
        Rect.fromLTWH(x, y + 32, 264, 45),
        41,
        color('detailColor'),
        bold: true,
      );
    }
    for (var i = 0; i < footer.length; i++) {
      final name = footer[i], width = 548 / footer.length, x = 26 + i * width;
      label(
        canvas,
        t(name == 'eta' ? 'panel_eta' : 'panel_metric_$name'),
        Rect.fromLTWH(x, 428, width - 10, 30),
        25,
        ink,
      );
      label(
        canvas,
        values[name]!,
        Rect.fromLTWH(x, 461, width - 10, 38),
        34,
        name == 'temperature'
            ? temperatureAlert
                  ? warning
                  : color('temperatureColor')
            : color('detailColor'),
        bold: true,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PanelPainter old) => true;
}
