# The One POS (`one_pos`)

Flutter point-of-sale app (Android primary; iOS/macOS targets exist but are not verified in this repository).

The engineering audit and the full issue history live in `PROJECT_AUDIT_AR.md` (Arabic).

## Architecture

- Feature-first: `lib/features/<feature>/{data,presentation}`; shared code in `lib/core`.
- `data/models`, `data/datasources`; `presentation/manager` (Blocs), `presentation/screens`, `presentation/widgets`.
- State management: `flutter_bloc` with **Blocs only** (no Cubits). There is no domain/repository layer: Blocs call data sources directly.
- Shared state base: `BaseState<T>` (`lib/core/bloc/base_state/base_state.dart`). Lookup pickers use `LookupState<T, K>` (`lookup_state.dart`), which extends `BaseState<T>` and adds the selection.
- Networking: `GenericDataSource` → `BaseApiConsumer` (Dio). Failures are `Either<Failure, T>`; user-facing messages come from translation keys, never raw exception text.
- Lookups are cached for 10 minutes in `LookupCache`; load events accept `forceRefresh` to bypass it. The cache is cleared on login/logout.
- DI: `get_it` (`lib/core/di`).
- Localization: `easy_localization`, files in `assets/translation/{ar,en,fr}.json`. Use `context.isArabic` for language checks.

## Code conventions

- No comments in Dart files.
- Keep every hand-written Dart file at or below 250 lines.
- Every user-facing string goes through a translation key that exists in `ar`, `en` and `fr` (enforced by `test/core/translation_coverage_test.dart`).

## Verification

Run one heavy Flutter process at a time.

```bash
flutter pub get
flutter analyze
flutter test -j 2 test/core test/models test/widget_test.dart <every folder in test/features except receipt_designer>
flutter test -j 1 --timeout 90s test/features/receipt_designer
flutter build apk --debug
```

Expected state at the time of writing: `flutter analyze` reports 0 errors and 0 warnings. In `test/features/receipt_designer`, three tests need the reference folder `design/`, which is not in the repository; they fail until it is restored.

## Continuous integration

There is no CI configuration in this repository. Analysis, tests and builds are run manually (audit item TEST-015).
