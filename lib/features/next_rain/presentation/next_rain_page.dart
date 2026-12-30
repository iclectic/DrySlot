import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../core/widgets/atmospheric_scaffold.dart';
import '../../../core/widgets/weather_state_guard.dart';
import '../../weather_core/domain/weather_models.dart';

const _wetThresholdMm = 0.08;

class NextRainPage extends StatelessWidget {
  const NextRainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AtmosphericScaffold(
      title: 'Next rain',
      subtitle: 'Rainfall estimates by forecast time. Timing is approximate.',
      showBack: true,
      body: WeatherStateGuard(
        builder: (context, ref, state, report, guidance) => NextRainTimeline(
          forecasts: report.minutely,
          nextHour: guidance.nextHour,
          currentRainTime: report.current.precipitationMm >= _wetThresholdMm
              ? report.current.time
              : null,
        ),
      ),
    );
  }
}

class NextRainTimeline extends StatelessWidget {
  const NextRainTimeline({
    super.key,
    required this.forecasts,
    required this.nextHour,
    this.currentRainTime,
  });

  final List<MinuteForecast> forecasts;
  final NextHourInsight nextHour;
  final DateTime? currentRainTime;

  @override
  Widget build(BuildContext context) {
    final slots = forecasts.take(8).toList(growable: false);
    final wet = _firstWetSlots(slots);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: <Widget>[
        if (_hasFourConsecutiveSlots(slots)) ...[
          AppSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  nextHour.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  nextHour.detail,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  nextHour.departureAdvice,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ] else if (currentRainTime case final time?) ...[
          AppSurfaceCard(
            child: Text(
              'Rain reported at ${formatClock(time)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 16),
        ],
        AppSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rain in the forecast',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              Text(
                _rainSummary(slots, wet),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (wet.isNotEmpty) ...[
                const SizedBox(height: 6),
                const Text('Rain may start or stop between readings.'),
              ],
            ],
          ),
        ),
        if (slots.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Timeline', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          ...slots.map(
            (slot) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 72,
                      child: Text(
                        formatClock(slot.time),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Expanded(
                      child: ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: min(slot.precipitationMm / 1.2, 1),
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 74,
                      child: Text(
                        _rainAmount(slot.precipitationMm),
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// The current adapters supply quarter-hour samples, sometimes derived from
// hourly data. Their timestamps are not exact rain onset or clearance times.
const _interval = Duration(minutes: 15);

bool _hasFourConsecutiveSlots(List<MinuteForecast> slots) {
  if (slots.length < 4) return false;
  for (var i = 1; i < 4; i++) {
    if (slots[i].time.difference(slots[i - 1].time) != _interval) return false;
  }
  return true;
}

List<MinuteForecast> _firstWetSlots(List<MinuteForecast> slots) {
  final wet = <MinuteForecast>[];
  for (final slot in slots) {
    if (slot.precipitationMm < _wetThresholdMm) {
      if (wet.isNotEmpty) break;
      continue;
    }
    if (wet.isNotEmpty && slot.time.difference(wet.last.time) != _interval) {
      break;
    }
    wet.add(slot);
  }
  return wet;
}

String _rainSummary(List<MinuteForecast> slots, List<MinuteForecast> wet) {
  if (slots.isEmpty) return 'Short-range forecast unavailable';
  if (wet.isEmpty) return 'No significant rain in the readings shown';
  final first = formatClock(wet.first.time);
  if (wet.length == 1) return 'Rain possible around $first';
  return 'Wet readings from $first to ${formatClock(wet.last.time)}';
}

// Keep readings on opposite sides of the threshold visually distinct.
String _rainAmount(double mm) {
  if (mm > 0.04 && mm < _wetThresholdMm) return '<0.08 mm';
  if (mm >= _wetThresholdMm && mm < 0.1) return '${mm.toStringAsFixed(2)} mm';
  return formatRain(mm);
}
