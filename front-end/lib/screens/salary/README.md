Salary module

Structure:

- `models/` - contains `salary_model.dart` defining `SalaryRecord` and `SalarySummary`.
- `services/` - contains `salary_service.dart` for API calls and mock data fallback.
- `provider/` - contains `salary_provider.dart` which manages state using `ChangeNotifier`.
- `widgets/` - UI components: `salary_header_widget.dart`, `salary_summary_widget.dart`, `salary_card_widget.dart`.
- `salary_detail_screen.dart` - The main screen that composes widgets and uses the provider.

Notes:

- The service uses `http` package and falls back to mock data when the backend is unreachable.
- To use the provider, register `SalaryProvider` in your app's root `MultiProvider`.

Next steps:

- Wire provider into app (wrap root with `ChangeNotifierProvider(create: (_) => SalaryProvider())`).
- Connect real backend endpoints or adapt `salary_service.dart` to match your API.

-

Polish the salary detail view (more fields, clearer layout).

Add a confirm/review screen before finalizing (show diffs/changes).

Implement export-to-share using share_plus and save to user Documents (update pubspec.yaml).

Add search/filter UI in the header using SalaryProvider.searchSalaries and getSalariesByDepartment.
