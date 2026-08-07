# Assessment Verification Checklist

Checked items were verified against the final source. Environment-specific runtime gaps are left unchecked rather than overstated.

## Functional and UI Requirements

- [x] One Flutter codebase contains both Web and Android targets.
- [x] Web production build completes and the responsive UI/workflow passes Web-sized widget tests.
- [x] Android debug APK builds and its v2 signature verifies.
- [ ] Live Chrome and Android device/emulator smoke tests: the supplied environment had no Android target and its Chrome renderer crashed; reviewer launch commands are documented.
- [x] Lead list shows name, company, status, and last-contact date.
- [x] Add lead flow.
- [x] Edit lead flow.
- [x] Delete confirmation and post-delete refresh.
- [x] Search by lead name and company.
- [x] Status filter.
- [x] New, Contacted, Qualified, Won, and Lost statuses.
- [x] Distinct status colors and badges.
- [x] Loading state.
- [x] Filter-aware and first-use empty states.
- [x] Full-page and inline error states with retry where appropriate.
- [x] Reusable add/edit form with client validation, saving state, and error feedback.
- [x] Desktop table and mobile card layouts.

## Backend Requirements

- [x] ASP.NET Core Web API targeting .NET 8.
- [x] GET, GET-by-ID, POST, PUT, and DELETE REST endpoints.
- [x] Search, status, and combined query parameters.
- [x] Server-side request validation and validation problem responses.
- [x] Appropriate 200, 201, 204, 400, and 404 responses.
- [x] EF Core with SQLite persistence.
- [x] Initial EF Core migration.
- [x] Eight fictional seed leads with idempotent first-run seeding.
- [x] Swagger/OpenAPI available at `/swagger`.
- [x] Local-development CORS configuration.

## Verification Evidence

- [x] `dotnet restore` passes.
- [x] `dotnet build --no-restore` passes with zero warnings and errors.
- [x] Backend integration tests pass.
- [x] Live API CRUD, search, filter, validation, 404, Swagger, and health checks pass.
- [x] A created lead persisted across an API restart, then deletion returned the database to eight seeds.
- [x] `flutter pub get` passes.
- [x] `flutter analyze` passes with no issues.
- [x] Flutter model, API, widget, workflow, and golden tests pass.
- [x] `flutter build web --release` passes.
- [x] Android debug APK assembly and signature verification pass.
- [x] Web and mobile dashboard/form screenshots were rendered from the real Flutter widgets and visually reviewed.

## Submission Quality

- [x] Root README includes setup, run commands, architecture, API, configuration, assumptions, limitations, and screenshots.
- [x] `PROJECT_EXPLANATION.md` covers the requested 20 technical topics.
- [x] `INTERVIEW_QUESTIONS.md` contains 32 answers based on this implementation.
- [x] Generated build output, runtime SQLite files, IDE files, and secrets are ignored.
- [x] Repository secret and machine-specific path scan completed.
- [x] Local Git repository has incremental commits and no fabricated remote.
