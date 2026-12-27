import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../date_fmt.dart';
import '../l10n.dart';
import '../widgets/common.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    final s = S(store.lang);
    final dates = Dates(store.lang);
    final scheme = Theme.of(context).colorScheme;
    final bars = store.weeklyBars;
    final days = store.weekDays;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          Text(s.stats, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            s.lastSevenDays,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.done_all_rounded, size: 20, color: scheme.primary),
                      const SizedBox(height: 10),
                      Text(
                        '${store.completedLastSeven.length}',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.completedThisWeek,
                        style: TextStyle(fontSize: 11.5, height: 1.4, color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 20,
                        color: Color(0xFFE8A33D),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.dayStreak(store.streak),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.streak,
                        style: TextStyle(fontSize: 11.5, height: 1.4, color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(s.lastSevenDays, style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    Text(
                      '${bars.fold<int>(0, (a, b) => a + b)} ${s.tasksDone}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 132,
                  child: CustomPaint(
                    painter: _BarPainter(
                      values: bars,
                      labels: days.map(dates.weekdayShort).toList(),
                      barColor: scheme.primary,
                      mutedColor: scheme.primaryContainer,
                      textColor: scheme.onSurfaceVariant,
                      lastColor: scheme.primary,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(s.byList, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 14),
                for (final list in store.lists) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: list.colorValue,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                list.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${store.doneInList(list.id)}/${store.totalInList(list.id)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: store.totalInList(list.id) == 0
                                ? 0
                                : store.doneInList(list.id) / store.totalInList(list.id),
                            minHeight: 6,
                            backgroundColor: scheme.surfaceContainerHighest,
                            color: list.colorValue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.values,
    required this.labels,
    required this.barColor,
    required this.mutedColor,
    required this.textColor,
    required this.lastColor,
  });

  final List<int> values;
  final List<String> labels;
  final Color barColor;
  final Color mutedColor;
  final Color textColor;
  final Color lastColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxValue = math.max(1, values.reduce(math.max));
    const labelHeight = 20.0;
    final chartHeight = size.height - labelHeight;
    final slot = size.width / values.length;
    final barWidth = math.min(18.0, slot * 0.45);

    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      final height = value == 0 ? 4.0 : (value / maxValue) * (chartHeight - 18);
      final centerX = size.width - (slot * i + slot / 2);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - barWidth / 2, chartHeight - height, barWidth, height),
        const Radius.circular(6),
      );
      final isLast = i == values.length - 1;
      canvas.drawRRect(
        rect,
        Paint()..color = value == 0 ? mutedColor.withValues(alpha: 0.5) : (isLast ? lastColor : barColor.withValues(alpha: 0.72)),
      );

      final label = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 10,
            color: textColor,
            fontWeight: FontWeight.w700,
            fontFamily: 'Almarai',
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      label.paint(canvas, Offset(centerX - label.width / 2, chartHeight + 4));

      if (value > 0) {
        final count = TextPainter(
          text: TextSpan(
            text: '$value',
            style: TextStyle(
              fontSize: 9.5,
              color: textColor,
              fontWeight: FontWeight.w800,
              fontFamily: 'Almarai',
            ),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        count.paint(canvas, Offset(centerX - count.width / 2, chartHeight - height - 14));
      }
    }
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.barColor != barColor;
}
