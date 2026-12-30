import 'package:dry_slots/features/next_rain/presentation/next_rain_page.dart';
import 'package:dry_slots/features/weather_core/domain/weather_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

MinuteForecast slot(int minute, [double rain = 0.2]) => MinuteForecast(
  time: DateTime.utc(2026, 12, 30, 10, minute),
  precipitationMm: rain,
  weatherCode: 61,
  windSpeedKph: 10,
  visibilityMeters: 10000,
  isDay: true,
);

Future<void> showTimeline(
  WidgetTester tester,
  List<MinuteForecast> slots, {
  DateTime? currentRainTime,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: NextRainTimeline(
          forecasts: slots,
          currentRainTime: currentRainTime,
          nextHour: const NextHourInsight(
            title: 'Next hour guidance',
            detail: 'Forecast detail',
            departureAdvice: 'Departure advice',
            tone: AdviceTone.watch,
            maxPrecipitationMm: 0.2,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'stops at the first dry reading and keeps later showers visible',
    (tester) async {
      await showTimeline(tester, [
        slot(0, 0),
        slot(15, 0.08),
        slot(30),
        slot(45, 0.07),
        slot(60),
      ]);
      expect(
        find.text('Wet readings from 10:15 am to 10:30 am'),
        findsOneWidget,
      );
      expect(find.text('Next hour guidance'), findsOneWidget);
      expect(find.text('Confidence'), findsNothing);
      expect(find.text('Rain end'), findsNothing);
      expect(find.text('0.08 mm'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('<0.08 mm'), 100);
      expect(find.text('<0.08 mm'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('11:00 am'), 100);
      expect(find.text('11:00 am'), findsOneWidget);
    },
  );

  testWidgets('a gap, duplicate or reversed time breaks the wet sequence', (
    tester,
  ) async {
    for (final minute in [30, 0, -15]) {
      await showTimeline(tester, [
        slot(0),
        slot(minute),
        slot(minute + 15),
        slot(minute + 30),
      ]);
      expect(find.text('Rain possible around 10:00 am'), findsOneWidget);
      expect(find.text('Next hour guidance'), findsNothing);
    }
  });

  testWidgets('a single wet reading does not promise a clearance time', (
    tester,
  ) async {
    await showTimeline(tester, [slot(0, 0), slot(15)]);
    expect(find.text('Rain possible around 10:15 am'), findsOneWidget);
    expect(find.text('Next hour guidance'), findsNothing);
    expect(find.text('Rain end'), findsNothing);
  });

  testWidgets('distinguishes no data from a short dry forecast', (
    tester,
  ) async {
    await showTimeline(tester, []);
    expect(find.text('Short-range forecast unavailable'), findsOneWidget);
    expect(find.text('Timeline'), findsNothing);
    expect(find.text('Next hour guidance'), findsNothing);

    await showTimeline(tester, [slot(0, 0)]);
    expect(
      find.text('No significant rain in the readings shown'),
      findsOneWidget,
    );
    expect(find.text('Next hour guidance'), findsNothing);
  });

  testWidgets('preserves current rain when hour guidance is incomplete', (
    tester,
  ) async {
    await showTimeline(tester, [slot(15, 0)], currentRainTime: slot(0).time);
    expect(find.text('Rain reported at 10:00 am'), findsOneWidget);
    expect(find.text('Next hour guidance'), findsNothing);
  });

  testWidgets('uses only the displayed readings, including across midnight', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await showTimeline(tester, [
      for (var i = 0; i < 9; i++) slot(13 * 60 + i * 15, i < 3 ? 0 : 0.2),
    ]);
    expect(find.text('Wet readings from 11:45 pm to 12:45 am'), findsOneWidget);
    expect(find.text('Rain end'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
