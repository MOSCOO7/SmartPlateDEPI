import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app_theme.dart';

class ChartPoint {
  const ChartPoint({
    required this.label,
    required this.axisLabel,
    required this.value,
  });

  final String label;
  final String axisLabel;
  final int? value;
}

class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    required this.points,
    required this.target,
    required this.targetLabel,
    required this.unloggedLabel,
    this.height = 150,
    this.highlightIndex = -1,
    super.key,
  });

  final List<ChartPoint> points;
  final int? target;
  final String targetLabel;
  final String unloggedLabel;
  final double height;
  final int highlightIndex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    if (points.isEmpty) return const SizedBox.shrink();

    final maxValue = [
      1.0,
      target?.toDouble() ?? 0,
      ...points.map((p) => p.value?.toDouble() ?? 0),
    ].reduce(math.max);
    final scale = maxValue * 1.18;
    final targetY = height * (1 - (target ?? 0) / scale);
    final labelStep = points.length > 10 ? 3 : 1;

    return Semantics(
      label:
          '$targetLabel. '
          '${points.map((p) => '${p.label} ${p.value ?? unloggedLabel}').join(', ')}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final chartWidth = math.max(
            constraints.maxWidth,
            points.length * (labelStep == 1 ? 26.0 : 30.0),
          );
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: chartWidth,
              child: Column(
                children: [
                  SizedBox(
                    height: height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (target != null)
                          Positioned(
                            left: 0,
                            right: 0,
                            top: targetY,
                            height: 1,
                            child: CustomPaint(
                              painter: _DashedLinePainter(
                                color: colors.textTertiary,
                              ),
                            ),
                          ),
                        if (target != null)
                          Positioned(
                            right: 0,
                            top: math.max(0, targetY - 24),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.surfacePrimary,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  targetLabel,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: colors.textTertiary,
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < points.length; i++)
                                Expanded(
                                  child: Padding(
                                    padding:
                                        const EdgeInsetsDirectional.symmetric(
                                          horizontal: 3,
                                        ),
                                    child: points[i].value == null
                                        ? null
                                        : Align(
                                            alignment: Alignment.bottomCenter,
                                            child: FractionallySizedBox(
                                              heightFactor:
                                                  (points[i].value! / scale)
                                                      .clamp(0.04, 1),
                                              child: Container(
                                                constraints:
                                                    const BoxConstraints(
                                                      maxWidth: 26,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: i == highlightIndex
                                                      ? AppChrome.mint
                                                      : AppChrome.mint
                                                            .withValues(
                                                              alpha: 0.34,
                                                            ),
                                                  borderRadius:
                                                      const BorderRadius.vertical(
                                                        top: Radius.circular(8),
                                                        bottom: Radius.circular(
                                                          4,
                                                        ),
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      for (var i = 0; i < points.length; i++)
                        Expanded(
                          child: Text(
                            i % labelStep == 0 ? points[i].axisLabel : '',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: i == highlightIndex
                                      ? colors.textAccent
                                      : colors.textTertiary,
                                  fontSize: 10.5,
                                  fontWeight: i == highlightIndex
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class MacroDonut extends StatelessWidget {
  const MacroDonut({
    required this.proteinPercent,
    required this.carbsPercent,
    required this.fatPercent,
    this.size = 112,
    this.centerText,
    this.centerSubtext,
    super.key,
  });

  final int proteinPercent;
  final int carbsPercent;
  final int fatPercent;
  final double size;
  final String? centerText;
  final String? centerSubtext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartPlateColors>()!;
    return Semantics(
      label:
          'Protein $proteinPercent percent, carbs $carbsPercent percent, '
          'fat $fatPercent percent',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _DonutPainter(
                protein: proteinPercent,
                carbs: carbsPercent,
                fat: fatPercent,
                track: colors.progressTrack,
                proteinColor: colors.protein,
                carbsColor: colors.carbs,
                fatColor: colors.fat,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (centerText != null)
                  Text(
                    centerText!,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                if (centerSubtext != null)
                  Text(
                    centerSubtext!,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: colors.textTertiary, fontSize: 9.5),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WeightSparkline extends StatelessWidget {
  const WeightSparkline({
    required this.values,
    this.height = 58,
    this.color,
    super.key,
  });

  final List<double> values;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values,
          color: color ?? AppChrome.mint,
          fill: (color ?? AppChrome.mint).withValues(alpha: 0.12),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    const dash = 5.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + dash, size.width), 0),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.track,
    required this.proteinColor,
    required this.carbsColor,
    required this.fatColor,
  });

  final int protein;
  final int carbs;
  final int fat;
  final Color track;
  final Color proteinColor;
  final Color carbsColor;
  final Color fatColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.12;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.width - stroke) / 2,
    );
    final background = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(rect.center, rect.width / 2, background);

    final total = math.max(1, protein + carbs + fat);
    final segments = [
      (protein / total, proteinColor),
      (carbs / total, carbsColor),
      (fat / total, fatColor),
    ];
    const gap = 0.055;
    var start = -math.pi / 2;
    for (final (fraction, color) in segments) {
      final sweep = (fraction * math.pi * 2) - gap;
      if (sweep <= 0) continue;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start + gap / 2, sweep, false, paint);
      start += fraction * math.pi * 2;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.protein != protein ||
      oldDelegate.carbs != carbs ||
      oldDelegate.fat != fat ||
      oldDelegate.track != track;
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.color,
    required this.fill,
  });

  final List<double> values;
  final Color color;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = math.max(0.01, maxValue - minValue);
    final points = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(
          (i / (values.length - 1)) * size.width,
          size.height -
              4 -
              ((values[i] - minValue) / range) * (size.height - 10),
        ),
    ];

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      line.lineTo(points[i].dx, points[i].dy);
    }
    final area = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fill, fill.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(points.last, 3.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}
