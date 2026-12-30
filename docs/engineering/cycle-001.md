# Cycle 001 · Forecast notification reliability

DrySlot is a Flutter app for UK weather decisions. This cycle selected a small reliability change that prevents offline forecasts from generating actionable phone notifications. The code and a regression test are in [draft PR #2](https://github.com/iclectic/DrySlot/pull/2). The owner retains merge approval.

## Baseline and prior work

- Reviewed `main` at `3baf32c`, including GoRouter navigation, Riverpod state, provider adapters, Hive caching, foreground and Workmanager notification paths, seven unit test files with 29 existing cases, platform settings, dependencies, and recent history.
- No CI workflow or standalone repository licence was found on that revision. The only initial open PR was ImgBot's image optimisation. The existing [Phase 0 audit](https://github.com/iclectic/DrySlot/tree/audit/phase-0-production-readiness) and [native-build branch](https://github.com/iclectic/DrySlot/tree/fix/ds-001-native-builds) already record wider assessment, native fixes, and results from an earlier toolchain.
- Three native agents handled research and UX, architecture and defensive reliability, and QA and critical review. The orchestrator implemented the fix and recorded the outcome. QA independently reviewed the patch and checked the regression fixture against the model signatures.

## Research and prioritisation

| Priority | Opportunity | Evidence and trade-offs |
| --- | --- | --- |
| High · selected | Prevent alerts from fallback data | Both forecast refresh paths reach the same checker. Saved and demo reports already carry a fallback flag. Checking it before alert delivery is low effort, with minimal maintenance or regression risk. During an outage users keep the in-app forecast and proactive alerts resume after a live refresh. [Breezy Weather update policy](https://github.com/breezy-weather/breezy-weather/blob/main/docs/UPDATES.md) |
| High · next | Show saved or simulated forecast provenance on Home and Next Rain | The active screens can be more explicit about source and age. Reuse shared state and verify that screen readers announce meaningful status updates. Moderate UI effort and no new personal data. [W3C status messages](https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html) |
| High | Correct Next Rain timing and confidence | Separated wet slots can be combined into one reported interval, and slot count is used as a confidence proxy. Cover missing and interrupted intervals and account for interpolated provider data. Moderate change with user-facing timing risk. [Open-Meteo forecast definitions](https://github.com/open-meteo/open-meteo-website/blob/main/src/routes/en/docs/+page.svelte#L615-L625) |
| High · existing work | Review the native-build branch | The Phase 0 audit records Android desugaring and Sentry build errors. The follow-up branch addresses platform and dependency compatibility. Confirm locked builds and device startup during review. |
| Medium | Isolate forecast refresh from the warning feed and review privacy disclosures | The current warnings request precedes forecast retrieval. Evaluate independent fetches and review the statements about runtime destinations against actual flows. |
| Medium · experiment | Assess duration-aware dry windows | Walkers and people planning errands may need enough consecutive dry time for a chosen duration. Start with existing forecast data and fixtures around daylight saving and device versus location time. Defer new data collection or services. |

## Change, evidence and open decisions

The single shared notification gate checks the report's existing fallback flag before any cooldown state is touched. This covers foreground and background delivery without changing the provider interface or cached display. The regression exercises all three alert types, verifies no fallback delivery or preference write, and expects each alert on the equivalent live report. This local rule needed no architecture change.

The initial application diff passed `git diff --check` and independent source review. The cloud proxy returned 403 for the required Flutter Dart SDK artifact. Dependency setup, the added regression, full tests, analysis, APK build and device startup remain pending. The audit branch's 29 passing tests are historical and excluded from this cycle's results.

A defensive check queried Pub's advisory feed for all 147 hosted lockfile packages. Six advisory ranges were returned across four packages. The locked versions were outside those ranges. This did not cover native dependencies. No performance benchmark was run. [Pub advisory endpoint example](https://pub.dev/api/packages/dio/advisories)

Apply the saved Flutter artifact domain change in the cloud setup, then run the focused test, the full test suite, and analysis. Coordinate mobile validation with the existing native-build branch. The owner can review the programme and choose whether to activate it on an authorised persistent host.

The external scheduler passed Bash syntax and systemd unit checks. A disposable Git checkout with a stub Codex client exercised due-date and manual launches, the overlap lock, the dirty-checkout guard, and creation of a branch from remote `main`. The scheduled Codex session has not been run on a persistent host.
