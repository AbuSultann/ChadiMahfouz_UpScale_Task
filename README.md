# Upscale Leads

Upscale Leads is a lightweight internal lead tracker built for the Upscale Hub Software Development Internship Assessment. A single responsive Flutter application serves Web and Android, while an ASP.NET Core API provides validated REST endpoints and persistent SQLite storage.

## Features

- View a seeded lead pipeline with useful summary metrics.
- Add, edit, and delete leads; deletion requires confirmation.
- Search by lead or company name with a short debounce.
- Filter by New, Contacted, Qualified, Won, or Lost status.
- Display consistent, accessible status badges throughout the UI.
- Edit the last-contact date in the shared add/edit form.
- Show loading, empty, recoverable error, and saving states.
- Adapt from a desktop table layout to mobile cards from one codebase.
- Return clear client- and server-side validation messages.

## Tech Stack

Frontend:

- Flutter 3.44.9 and Dart 3.12.2
- Material 3 and bundled Roboto typography
- Riverpod 3 for state management and dependency wiring
- `http` for REST/JSON calls
- `intl` for date formatting

Backend:

- .NET 8 and ASP.NET Core Web API
- Entity Framework Core 8
- SQLite
- Swagger/OpenAPI through Swashbuckle
- xUnit integration tests using `WebApplicationFactory`

## Architecture

The project deliberately keeps the architecture small enough to explain in an interview. Flutter widgets render immutable model/state data; a Riverpod controller coordinates API operations; the API service owns HTTP and JSON details. On the server, a controller validates HTTP input and uses an injected EF Core database context. DTOs keep the public API contract separate from the database entity.

```text
Flutter UI
    |
Riverpod LeadsController
    |
LeadsApiService
    |  HTTP / JSON
ASP.NET Core LeadsController
    |
EF Core LeadsDbContext
    |
SQLite
```

## Project Structure

```text
upscale-leads/
|-- frontend/
|   |-- lib/models/       # Lead and status JSON models
|   |-- lib/providers/    # Riverpod state and actions
|   |-- lib/screens/      # Lead list and reusable add/edit form
|   |-- lib/services/     # API URL, HTTP client, friendly errors
|   |-- lib/widgets/      # Cards, table, metrics, badges, empty state
|   |-- lib/theme/        # Material 3 theme
|   |-- test/             # Model, API, widget, workflow, and golden tests
|   |-- android/          # Android host project
|   `-- web/              # Web host project
|-- backend/
|   |-- Controllers/      # REST endpoints
|   |-- Data/             # DbContext and fictional seed data
|   |-- DTOs/             # Validated request and response contracts
|   |-- Migrations/       # Initial SQLite migration
|   `-- Models/           # EF Core Lead entity and LeadStatus enum
|-- backend.tests/        # API integration tests
|-- screenshots/          # Web and mobile widget renders
|-- PROJECT_EXPLANATION.md
|-- INTERVIEW_QUESTIONS.md
`-- ASSESSMENT_CHECKLIST.md
```

## Setup Requirements

- .NET SDK 8.0 or later
- Flutter 3.44 or a compatible stable release
- Chrome or another supported browser for Flutter Web
- Android Studio/SDK, Android platform tools, and JDK 17 for Android
- An Android emulator, connected device, or Chrome target as appropriate

No external database server is required. The first backend launch applies the committed migration, creates `backend/upscale-leads.db`, and inserts eight fictional leads if the database is empty.

## Running the Backend

From the project root:

```powershell
dotnet restore
dotnet run --project backend/UpscaleLeads.Api.csproj
```

- API: `http://localhost:5168`
- Swagger UI: `http://localhost:5168/swagger`
- Health check: `http://localhost:5168/health`

The launch profile fixes the development HTTP port at `5168`, matching the Flutter defaults. Stop the API with `Ctrl+C`.

## Running Flutter Web

Keep the backend running, then open a second terminal from the project root:

```powershell
cd frontend
flutter pub get
flutter run -d chrome
```

Web uses `http://localhost:5168` by default. To point it elsewhere:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:7000
```

The API enables a permissive local-development CORS policy so a Flutter development server on a changing localhost port can call it.

## Running Android

Start an Android emulator, keep the backend running, then from `frontend/` run:

```powershell
flutter devices
flutter run -d <android-device-id>
```

The default Android API URL is `http://10.0.2.2:5168`. Android emulators reserve `10.0.2.2` as the host machine, whereas `localhost` inside the emulator means the emulator itself. Clear-text HTTP is enabled only to support this local assessment setup.

For a physical device, put the computer and device on the same network, allow port `5168` through the local firewall if needed, bind the backend to an accessible interface, and provide the computer's LAN address:

```powershell
dotnet run --project backend/UpscaleLeads.Api.csproj -- --urls http://0.0.0.0:5168
cd frontend
flutter run -d <android-device-id> --dart-define=API_BASE_URL=http://<computer-lan-ip>:5168
```

Create a debug APK with:

```powershell
cd frontend
flutter build apk --debug
```

## API Endpoints

| Method | Endpoint | Description | Success |
| --- | --- | --- | --- |
| GET | `/api/leads` | List leads, newest contact first | `200 OK` |
| GET | `/api/leads/{id}` | Get one lead | `200 OK` |
| POST | `/api/leads` | Create a lead from JSON | `201 Created` |
| PUT | `/api/leads/{id}` | Replace editable lead values | `200 OK` |
| DELETE | `/api/leads/{id}` | Delete one lead | `204 No Content` |

List queries support `search`, `status`, or both:

```text
GET /api/leads?search=cedar
GET /api/leads?status=Qualified
GET /api/leads?search=maya&status=Qualified
```

Unknown IDs return `404 Not Found`. Invalid bodies and unsupported enum values return `400 Bad Request` with ASP.NET validation problem details.

Example create request:

```json
{
  "name": "Rana Khoury",
  "company": "Harbor Labs",
  "email": "rana.khoury@example.com",
  "phone": "+961 70 555 010",
  "status": "New",
  "lastContactDate": "2026-08-07"
}
```

## Data Model

| Field | Purpose |
| --- | --- |
| `Id` | SQLite-generated integer identifier |
| `Name` | Required lead name, 2-100 characters |
| `Company` | Required organization, 2-120 characters |
| `Email` | Optional validated email, up to 254 characters |
| `Phone` | Optional phone with a conservative 7-30 character format |
| `Status` | Required fixed enum: New, Contacted, Qualified, Won, Lost |
| `LastContactDate` | Editable date used to order and display leads |
| `CreatedAt` | UTC creation timestamp |
| `UpdatedAt` | UTC last-update timestamp |

## Validation

The reusable Flutter form validates required names and companies, email shape, phone characters/length, and status before sending. The API repeats all important validation with data annotations, rejects invalid enum JSON, trims inputs, converts blank optional values to `null`, and caps search text at 100 characters. Server responses remain the source of truth and are converted into useful UI messages.

## State Management Choice

Riverpod's `NotifierProvider` holds the current leads, filters, loading flag, and error message. It also exposes the create, update, delete, search, and filter actions. This removes networking from widgets without introducing a large repository/domain layer that would be disproportionate for a three-day assessment. The API service itself is injected through a provider, which makes the workflow straightforward to test with an HTTP mock.

## Persistence Choice

SQLite provides real persistence without requiring a separate service or credentials. EF Core supplies typed queries, migration-based schema setup, parameterized filtering, and async database operations. This combination is portable, reviewer-friendly, and appropriate for the project's size.

## Verification Commands

Run the complete automated checks from the root:

```powershell
dotnet restore
dotnet build --no-restore
dotnet test --no-build

cd frontend
flutter pub get
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

The deterministic screenshots are rendered from the real Flutter widget tree with the same responsive layouts and representative seed fixtures. Regenerate them from `frontend/` with:

```powershell
flutter test test/screenshot_golden_test.dart --update-goldens
```

## Assumptions

- The application represents one internal Business Development workspace; authentication and roles are outside the assessment scope.
- The five required statuses are the complete fixed pipeline.
- List filtering is performed by the API rather than locally.
- A new lead defaults to today's last-contact date, which can be changed in the form.
- Local development uses HTTP and the fixed backend port `5168`.
- The data volume is small enough that pagination is not yet necessary.

## Known Limitations and Improvements

- Add authentication and role-based authorization before a multi-user deployment.
- Add pagination, server-driven sorting, and saved views for larger lead sets.
- Add optimistic concurrency or audit history when multiple users can edit records.
- Add richer analytics and reminders without complicating the core CRUD screen.
- Add production HTTPS, environment-specific CORS origins, telemetry, and deployment configuration.
- Expand accessibility checks, keyboard navigation coverage, and device-matrix testing.
- Add release signing and continuous integration for production Android delivery.

## Screenshots

Desktop lead dashboard:

![Desktop lead dashboard](screenshots/web-leads.png)

Desktop add-lead form:

![Desktop add-lead form](screenshots/web-add-lead.png)

Mobile lead list:

![Mobile lead list](screenshots/mobile-leads.png)

Mobile add-lead form:

![Mobile add-lead form](screenshots/mobile-add-lead.png)

## Interview Preparation

Read [PROJECT_EXPLANATION.md](PROJECT_EXPLANATION.md) for an end-to-end walkthrough and [INTERVIEW_QUESTIONS.md](INTERVIEW_QUESTIONS.md) for likely project-specific questions and concise answers. Verification evidence and environment caveats are recorded in [ASSESSMENT_CHECKLIST.md](ASSESSMENT_CHECKLIST.md).
