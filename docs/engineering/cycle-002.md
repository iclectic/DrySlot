# Cycle 002 · Separate showers in Next Rain

30 December 2026 · Based on `main` at `20934fe`. No open issues. [Image optimisation](https://github.com/iclectic/DrySlot/pull/1), [fallback notifications](https://github.com/iclectic/DrySlot/pull/2), the [audit](https://github.com/iclectic/DrySlot/tree/audit/phase-0-production-readiness) and [native fixes](https://github.com/iclectic/DrySlot/tree/fix/ds-001-native-builds) cover different work.

## Decision

- **High, selected** · Next Rain paired the first wet reading with the last, even across a dry break. It also rated confidence by provider and sample count. A person planning a walk could miss a dry gap. This is a local presentation change with deterministic fixtures.
- **High, deferred** · Check forecast freshness and show saved or simulated data on Home and Next Rain. WeatherAPI can supply earlier hours of the day. Correcting this requires provider and location-time tests across screens.
- **Medium** · Isolate warning-feed failures from forecast refresh. This affects shared retry and error handling and needs separate outage tests.

[Open-Meteo](https://open-meteo.com/en/docs#minutely_15) describes quarter-hour accumulations and interpolation from hourly data. [Met Office guidance](https://weather.metoffice.gov.uk/guides/about-forecasts) explains the uncertainty in local shower timing. Neither source measures DrySlot accuracy. The adapters use different timestamp conventions, so this screen describes forecast readings without shifting times or estimating an exact clearance.

## Acceptance and review

Show only the first consecutive group at or above 0.08 mm among the eight displayed readings. Stop at a dry reading or any interval other than 15 minutes. Keep later showers visible. Distinguish absent, dry and single readings, remove unsupported confidence ratings and avoid full-hour advice on incomplete sequences.

Separate agents researched forecast interpretation, checked provider architecture and reviewed the implementation and tests. The implementer addressed both review findings by retaining a time-stamped current rain notice on sparse forecasts and distinguishing amounts on opposite sides of the threshold. The amount bar is decorative for screen readers. The scan is bounded to eight samples. No benchmark was run. No changes to networking, storage, permissions, dependencies, shared advice or notification delivery. No architectural decision or additional approval required. Ibim retains merge approval.

## Verification

- The GitHub source archive matched the remote Git tree. Direct Dart package retrieval hit a certificate error. The isolated validation cache used verified package archives and Flutter 3.41.3 with Dart 3.11.1.
- `flutter pub get --offline --enforce-lockfile` failed against the original files. The manifest requests `package_info_plus ^8.3.0` but the lockfile records 9.0.0. In the test copy only, offline resolution selected `package_info_plus 8.3.1` and `geolocator_linux 0.2.3`. The application and regression files matched the proposed changes byte for byte. No lockfile changes are included.
- Formatting passed. The first test run tried to read an off-screen row before scrolling. After fixing that test, all six focused widget tests and all 35 suite tests passed. Flutter analysis reported no issues. The independent reviewer rechecked both findings.
- The web debug build succeeded. Chromium was missing and its download returned 403. The Android debug package and default bundle builds lacked the Android software development kit. No mobile device was attached. The Flutter test device stopped at Hive initialisation because it lacked an application documents directory, before Next Rain could load.

Keep this change in draft. Reconcile the dependency lock with the [native-build work](https://github.com/iclectic/DrySlot/tree/fix/ds-001-native-builds), then repeat locked validation and check the timeline on a mobile device, including with a screen reader.
