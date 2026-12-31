import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// One series of a report chart (Annex E view options Bar / Graph).
class ChartSeries {
  final String label;
  final Color color;
  final List<double> values;
  const ChartSeries({
    required this.label,
    required this.color,
    required this.values,
  });
}

String _number(double v, {required bool percent}) => percent
    ? '${v.toStringAsFixed(1)}%'
    : v == v.roundToDouble()
    ? v.toStringAsFixed(0)
    : v.toStringAsFixed(1);

/// Colour square + name for each series.
class ChartLegend extends StatelessWidget {
  final List<ChartSeries> series;
  const ChartLegend({super.key, required this.series});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 14,
    runSpacing: 4,
    children: [
      for (final s in series)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Swatch(s.color),
            const SizedBox(width: 6),
            Text(s.label, style: AppTextStyles.caption),
          ],
        ),
    ],
  );
}

class _Swatch extends StatelessWidget {
  final Color color;
  const _Swatch(this.color);

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}

/// Horizontal stacked bars, one row per label, with the value of each series
/// (in legend order) at the end of the row.
class ReportStackedBars extends StatelessWidget {
  final List<String> labels;
  final List<ChartSeries> series;

  const ReportStackedBars({
    super.key,
    required this.labels,
    required this.series,
  });

  @override
  Widget build(BuildContext context) {
    double total(int i) => series.fold(0, (sum, s) => sum + s.values[i]);
    final highest = [
      for (var i = 0; i < labels.length; i++) total(i),
    ].fold<double>(1, math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (series.length > 1) ChartLegend(series: series),
        const SizedBox(height: 8),
        for (var i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(labels[i], style: AppTextStyles.caption),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => Row(
                      children: [
                        for (final s in series)
                          if (s.values[i] > 0)
                            Container(
                              width: math.max(
                                0,
                                (c.maxWidth - 2 * series.length) *
                                    s.values[i] /
                                    highest,
                              ),
                              height: 14,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                color: s.color,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 56,
                  child: Text(
                    [
                      for (final s in series)
                        _number(s.values[i], percent: false),
                    ].join(' / '),
                    textAlign: TextAlign.end,
                    style: AppTextStyles.mono.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Line graph from zero. Tap or drag to read the values of one point.
class ReportLineChart extends StatefulWidget {
  final List<String> labels;
  final List<ChartSeries> series;

  /// Values are percentages: the axis goes to 100.
  final bool percent;

  const ReportLineChart({
    super.key,
    required this.labels,
    required this.series,
    this.percent = false,
  });

  @override
  State<ReportLineChart> createState() => _ReportLineChartState();
}

class _ReportLineChartState extends State<ReportLineChart> {
  int? _selected;

  void _select(double dx, double width) {
    final last = widget.labels.length - 1;
    final plot = width - _LinesPainter.left - _LinesPainter.right;
    final i = last == 0
        ? 0
        : ((dx - _LinesPainter.left) / plot * last).round().clamp(0, last);
    if (i != _selected) setState(() => _selected = i);
  }

  @override
  void didUpdateWidget(ReportLineChart old) {
    super.didUpdateWidget(old);
    if (old.labels.length != widget.labels.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    final series = widget.series;
    if (labels.isEmpty) return const SizedBox.shrink();
    final i = _selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (series.length > 1) ChartLegend(series: series),
        const SizedBox(height: 8),
        Text(
          i == null
              ? 'Tap the graph to read a value.'
              : '${labels[i]}: ${[for (final s in series) '${s.label} ${_number(s.values[i], percent: widget.percent)}'].join(' · ')}',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, c) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _select(d.localPosition.dx, c.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _select(d.localPosition.dx, c.maxWidth),
            child: SizedBox(
              height: 190,
              width: c.maxWidth,
              child: CustomPaint(
                painter: _LinesPainter(
                  series: series,
                  selected: i,
                  percent: widget.percent,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: _LinesPainter.left),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  labels.first,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (labels.length > 1) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    labels.last,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LinesPainter extends CustomPainter {
  static const left = 36.0;
  static const right = 8.0;

  final List<ChartSeries> series;
  final int? selected;
  final bool percent;

  _LinesPainter({
    required this.series,
    required this.selected,
    required this.percent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0, bottom = 8.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    final highest = series.expand((s) => s.values).fold<double>(0, math.max);
    // Whole-number steps for counts, so the axis never shows "0.5 alerts".
    final max = percent ? 100.0 : math.max(4, (highest / 4).ceil() * 4);
    final count = series.first.values.length;
    double x(int i) => left + (count == 1 ? w / 2 : i / (count - 1) * w);
    double y(double v) => top + h - v / max * h;

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final v = max * i / 4;
      canvas.drawLine(Offset(left, y(v)), Offset(size.width, y(v)), grid);
      final text = TextPainter(
        text: TextSpan(
          text: v.toStringAsFixed(0),
          style: AppTextStyles.caption.copyWith(fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(0, y(v) - text.height / 2));
    }

    final picked = selected;
    if (picked != null && picked < count) {
      canvas.drawLine(
        Offset(x(picked), top),
        Offset(x(picked), top + h),
        Paint()
          ..color = AppColors.textMuted
          ..strokeWidth = 1,
      );
    }

    for (final s in series) {
      final path = Path()..moveTo(x(0), y(s.values.first));
      for (var i = 1; i < count; i++) {
        path.lineTo(x(i), y(s.values[i]));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      for (var i = 0; i < count; i++) {
        if (count > 20 && i != picked) continue;
        final at = Offset(x(i), y(s.values[i]));
        canvas
          ..drawCircle(at, 5, Paint()..color = Colors.white)
          ..drawCircle(at, 4, Paint()..color = s.color);
      }
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.series != series || old.selected != selected;
}

/// Pie with its values in the legend. The four biggest slices are named, the
/// rest are added together as "Other".
class ReportPieChart extends StatelessWidget {
  final Map<String, double> values;
  const ReportPieChart({super.key, required this.values});

  static const _colors = [
    AppColors.primary,
    AppColors.predictive,
    AppColors.maintenance,
    AppColors.primaryLight,
  ];

  @override
  Widget build(BuildContext context) {
    final sorted = values.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sorted.fold<double>(0, (sum, e) => sum + e.value);
    if (total == 0) return const SizedBox.shrink();
    final other = sorted
        .skip(_colors.length)
        .fold<double>(0, (sum, e) => sum + e.value);
    final slices = [
      for (var i = 0; i < math.min(sorted.length, _colors.length); i++)
        (label: sorted[i].key, value: sorted[i].value, color: _colors[i]),
      if (other > 0)
        (
          label: 'Other (${sorted.length - _colors.length})',
          value: other,
          color: AppColors.chipBorder,
        ),
    ];

    return Column(
      children: [
        SizedBox(
          width: 170,
          height: 170,
          child: CustomPaint(
            painter: _PiePainter([
              for (final s in slices) (s.value / total, s.color),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        for (final s in slices)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: _Swatch(s.color),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(s.label, style: AppTextStyles.caption)),
                const SizedBox(width: 8),
                Text(
                  '${_number(s.value, percent: false)} · ${_number(s.value * 100 / total, percent: true)}',
                  style: AppTextStyles.mono.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  final List<(double share, Color color)> slices;
  _PiePainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gap = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    var start = -math.pi / 2;
    for (final (share, color) in slices) {
      final sweep = share * 2 * math.pi;
      if (slices.length == 1) {
        canvas.drawOval(rect, Paint()..color = color);
        return;
      }
      canvas
        ..drawArc(rect, start, sweep, true, Paint()..color = color)
        ..drawArc(rect, start, sweep, true, gap);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.slices != slices;
}
