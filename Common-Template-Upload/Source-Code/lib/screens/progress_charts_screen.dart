import 'package:material_ui/material_ui.dart';

import '../models/strength_log.dart';
import '../services/reflection_service.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/section_card.dart';
import '../widgets/strength_bar.dart';

/// Feature 20: weekly and monthly progress charts and graphs.
class ProgressChartsScreen extends StatefulWidget {
  const ProgressChartsScreen({super.key});

  @override
  State<ProgressChartsScreen> createState() => _ProgressChartsScreenState();
}

class _ProgressChartsScreenState extends State<ProgressChartsScreen> {
  String _range = 'weekly';

  List<_ChartPoint> _buildPoints(List<StrengthLog> logs, bool weekly) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final Map<String, int> counts = <String, int>{};
    for (final StrengthLog log in logs) {
      counts[log.date] = (counts[log.date] ?? 0) + 1;
    }
    if (weekly) {
      return List<_ChartPoint>.generate(7, (int i) {
        final DateTime day = today.subtract(Duration(days: 6 - i));
        final String key = ReflectionService.formatDate(day);
        return _ChartPoint(
          label: <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1],
          detail: '${day.day}/${day.month}',
          value: counts[key] ?? 0,
        );
      });
    }
    return List<_ChartPoint>.generate(4, (int i) {
      final DateTime start = ReflectionService.weekStart(today)
          .subtract(Duration(days: 7 * (3 - i)));
      int total = 0;
      for (int d = 0; d < 7; d++) {
        total += counts[ReflectionService.formatDate(start.add(Duration(days: d)))] ?? 0;
      }
      return _ChartPoint(
        label: 'W${i + 1}',
        detail: '${start.day}/${start.month}',
        value: total,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = AppScope.of(context);
    final bool weekly = _range == 'weekly';
    final List<_ChartPoint> points = _buildPoints(controller.logs, weekly);
    final int total = points.fold<int>(0, (int sum, _ChartPoint p) => sum + p.value);
    final int peak = points.fold<int>(0, (int max, _ChartPoint p) => p.value > max ? p.value : max);
    final List<MapEntry<String, int>> tally = ReflectionService.tallyByStrength(controller.logs);
    final int maxTally = tally.isEmpty ? 1 : tally.first.value;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GradientHeader(
              title: 'Progress Charts',
              subtitle: 'See your strengths in action over time',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SegmentedButton<String>(
                      segments: const <ButtonSegment<String>>[
                        ButtonSegment<String>(
                            value: 'weekly', label: Text('Weekly')),
                        ButtonSegment<String>(
                            value: 'monthly', label: Text('Monthly')),
                      ],
                      selected: <String>{_range},
                      onSelectionChanged: (Set<String> selection) =>
                          setState(() => _range = selection.first),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title:
                          weekly ? 'Last 7 days' : 'Last 4 weeks',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: _SummaryPill(
                                  label: 'Total actions',
                                  value: '$total',
                                  color: AppPalette.purple,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SummaryPill(
                                  label: weekly ? 'Best day' : 'Best week',
                                  value: '$peak',
                                  color: AppPalette.blue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 210,
                            child: CustomPaint(
                              painter: _BarChartPainter(points: points),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Strength usage trend',
                      child: points.every((p) => p.value == 0)
                          ? const Text(
                              'Log a strength activity, challenge or task to see your trend line here.')
                          : SizedBox(
                              height: 170,
                              child: CustomPaint(
                                painter: _LineChartPainter(points: points),
                                child: const SizedBox.expand(),
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Most-used strengths overall',
                      child: tally.isEmpty
                          ? const Text('No strength logs yet.')
                          : Column(
                              children: <Widget>[
                                for (final entry in tally.take(6)) ...<Widget>[
                                  StrengthBar(
                                    label: entry.key.replaceAll('_', ' '),
                                    value: entry.value,
                                    maxValue: maxTally,
                                    color: AppPalette.violet,
                                    suffix: '${entry.value}x',
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartPoint {
  final String label;
  final String detail;
  final int value;

  const _ChartPoint({required this.label, required this.detail, required this.value});
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(value,
                style: TextStyle(
                    color: color, fontSize: 24, fontWeight: FontWeight.w800)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
}

class _BarChartPainter extends CustomPainter {
  final List<_ChartPoint> points;

  _BarChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final double baseline = size.height - 30;
    final double chartHeight = baseline - 18;
    final int maxValue = points.fold<int>(
      1,
      (int m, _ChartPoint p) => p.value > m ? p.value : m,
    );
    final double slotWidth = size.width / points.length;
    final double barWidth = slotWidth * 0.52;

    // Subtle horizontal gridlines
    final Paint grid = Paint()
      ..color = Colors.grey.withValues(alpha: 0.16)
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final double y = baseline - chartHeight * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final TextPainter labelPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < points.length; i++) {
      final _ChartPoint point = points[i];
      final double center = slotWidth * i + slotWidth / 2;
      final double barHeight =
          point.value == 0 ? 4 : (point.value / maxValue) * chartHeight;
      final Rect rect = Rect.fromLTWH(
        center - barWidth / 2,
        baseline - barHeight,
        barWidth,
        barHeight,
      );
      final Paint barPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: <Color>[AppPalette.blue, AppPalette.violet],
        ).createShader(rect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        barPaint,
      );

      labelPainter.text = TextSpan(
        text: point.label,
        style: const TextStyle(
            color: AppPalette.purple, fontSize: 12, fontWeight: FontWeight.w700),
      );
      labelPainter.layout();
      labelPainter.paint(
          canvas, Offset(center - labelPainter.width / 2, baseline + 8));

      if (point.value > 0) {
        labelPainter.text = TextSpan(
          text: '${point.value}',
          style: TextStyle(
              color: AppPalette.purple.withValues(alpha: 0.9),
              fontSize: 11,
              fontWeight: FontWeight.w700),
        );
        labelPainter.layout();
        labelPainter.paint(
          canvas,
          Offset(center - labelPainter.width / 2, baseline - barHeight - 17),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter oldDelegate) => oldDelegate.points != points;
}

class _LineChartPainter extends CustomPainter {
  final List<_ChartPoint> points;

  _LineChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final int maxValue = points.fold<int>(
      1,
      (int m, _ChartPoint p) => p.value > m ? p.value : m,
    );
    final double padX = 18;
    final double top = 18;
    final double bottom = size.height - 26;
    final double stepX =
        points.length > 1 ? (size.width - padX * 2) / (points.length - 1) : 0;

    final List<Offset> coords = <Offset>[
      for (int i = 0; i < points.length; i++)
        Offset(
          padX + stepX * i,
          bottom - (points[i].value / maxValue) * (bottom - top),
        ),
    ];

    final Paint linePaint = Paint()
      ..color = AppPalette.purple
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 1; i < coords.length; i++) {
      canvas.drawLine(coords[i - 1], coords[i], linePaint);
    }

    final Paint dotPaint = Paint()..color = AppPalette.blue;
    for (final Offset point in coords) {
      canvas.drawCircle(point, 6, dotPaint);
      canvas.drawCircle(
          point, 3, Paint()..color = AppPalette.white);
    }

    final TextPainter labelPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    for (int i = 0; i < points.length; i++) {
      labelPainter.text = TextSpan(
        text: points[i].detail,
        style: const TextStyle(color: Colors.grey, fontSize: 11),
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(coords[i].dx - labelPainter.width / 2, bottom + 8),
      );
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter oldDelegate) => oldDelegate.points != points;
}
