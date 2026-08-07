# Upscale Leads: Project Explanation

This guide explains the implementation in interview-friendly language. It is accurate to the code in this repository and intentionally avoids architecture that the project does not use.

## 1. Overall Architecture

Upscale Leads has two applications. Flutter owns the user interface and sends JSON over HTTP. ASP.NET Core owns the API rules and uses Entity Framework Core to read and write SQLite. The server is the final authority for validation and persistence; Riverpod holds only the current UI state.

## 2. How Flutter Communicates with .NET

`LeadsApiService` builds a URI, calls the API with the Dart `http` package, checks the status code, and converts JSON into `Lead` objects. Create and update operations convert a `LeadDraft` to JSON. Web calls `localhost:5168`; an Android emulator calls `10.0.2.2:5168`, which maps back to the development computer.

## 3. How REST Works in This Project

Each URL represents a lead resource or collection. HTTP methods describe the action: GET reads, POST creates, PUT updates, and DELETE removes. The API is stateless: each request includes everything the controller needs. JSON is the request and response representation.

## 4. Why SQLite Was Chosen

SQLite stores the database in one local file, needs no database server, and persists across API restarts. That makes setup easy for an evaluator while still demonstrating real database work. It is a better fit than an in-memory list and much simpler than provisioning a hosted database for this assessment.

## 5. What Entity Framework Core Does

EF Core maps the `Lead` C# class to the `Leads` SQLite table. `LeadsDbContext` exposes that table as a `DbSet<Lead>`. LINQ expressions become parameterized SQL, migrations define the schema, and `SaveChangesAsync` inserts, updates, or deletes rows.

## 6. Dependency Injection in ASP.NET Core

`Program.cs` registers `LeadsDbContext` with `AddDbContext`. ASP.NET Core creates a correctly scoped context and supplies it to the `LeadsController` constructor. The controller does not open connections or construct the context itself, which simplifies lifecycle management and integration testing.

## 7. Backend Folders

- `Controllers/` translates HTTP requests into database operations and HTTP responses.
- `Data/` contains the EF Core context and first-run seed logic.
- `Models/` contains the database entity and fixed status enum.
- `DTOs/` contains the validated request type, response record, and mapping helpers.
- `Migrations/` records the versioned database schema.
- `Program.cs` configures DI, JSON enums, CORS, Swagger, errors, migration, seeding, and routes.

There is no separate service layer because the CRUD rules are small. Adding one now would mostly pass calls through without adding useful separation.

## 8. Major Flutter Folders

- `models/` parses API JSON and defines editable `LeadDraft` data.
- `services/` owns API addressing, HTTP/JSON calls, timeouts, and error translation.
- `providers/` owns lead list state and coordinates all API actions.
- `screens/` contains the responsive dashboard and shared add/edit form.
- `widgets/` contains reusable lead cards, table rows, metrics, status badges, and empty states.
- `theme/` centralizes Material 3 colors, typography, borders, and controls.

## 9. State Management

The `LeadsController` is a Riverpod `Notifier`. Its immutable `LeadsState` contains leads, loading state, active search text, status filter, and a friendly error. Widgets watch the state and rebuild only when Riverpod publishes a new value. Actions call the API and reload the current query so the UI stays consistent with the server.

## 10. CRUD Flow Example

When a user adds a lead, the shared form validates the fields and creates a `LeadDraft`. The Riverpod controller calls `LeadsApiService.createLead`, which POSTs JSON. ASP.NET validates a `LeadRequest`, maps it to a `Lead`, and saves through EF Core. The API returns `201 Created`; Riverpod reloads the active list and the dialog closes. Edit uses the same form with existing values and PUT. Delete first shows a confirmation dialog, then sends DELETE and reloads.

## 11. Search and Filter

Typing in search starts a 350 ms timer. Each new keystroke replaces the timer, which avoids a request for every character. Riverpod then requests `/api/leads?search=...`; status adds `status=Qualified`, for example. The API uses `LIKE` against name and company, optionally applies the enum condition, and orders the result by last contact date.

## 12. Validation

Flutter validates early so users get immediate feedback. ASP.NET validates again because callers can bypass Flutter. Data annotations enforce required fields, lengths, email format, phone format, and a required status. JSON enum conversion rejects unknown statuses. Optional blank strings are normalized to `null`, and controller responses use standard validation problem JSON.

## 13. CORS

Browsers enforce the same-origin policy. Flutter Web normally runs on a different local port from the API, so the backend's local-development CORS policy allows origins, headers, and methods. Android does not use browser CORS, but uses a different host address. A production version should restrict CORS to known HTTPS origins.

## 14. HTTP Status Codes

- `200 OK`: successful reads and updates.
- `201 Created`: a new lead was stored; the response also points to its resource URL.
- `204 No Content`: deletion succeeded and no body is needed.
- `400 Bad Request`: request JSON or validated fields are invalid.
- `404 Not Found`: the requested lead ID does not exist.

The Flutter service treats only the expected code as success and converts other responses into a readable `ApiException`.

## 15. async/await

HTTP and database I/O take time but should not block a thread or freeze the UI. Dart futures and C# tasks represent work that completes later. `await` lets the code read top-to-bottom while yielding during I/O. The Flutter form also checks `mounted` before using its context after an awaited operation.

## 16. API DTOs vs Database Entities

`Lead` is the EF Core entity and includes database-managed fields. `LeadRequest` contains only client-editable fields and validation rules. `LeadDto` is the stable response shape. This prevents callers from setting IDs or audit timestamps and allows the persistence model to change without automatically changing the API contract.

## 17. Error Handling

The API uses ASP.NET's exception handler and validation problem responses. The Flutter service applies a 12-second timeout, handles network, JSON, validation, and 404 cases, and exposes safe messages instead of raw exceptions. The dashboard shows a full retry state if the first load fails or a compact error if existing data can remain visible. Forms keep the dialog open and show an error while saving fails.

## 18. Responsive Flutter Design

`LayoutBuilder` and the available width select the presentation. At 860 logical pixels and above, leads appear in a table-inspired desktop view and Add Lead sits in the page header. Below that breakpoint, the same model data appears in touch-friendly cards with a floating Add Lead button. Filters stack on narrow screens, while the theme and reusable widgets keep both layouts consistent.

## 19. One Codebase for Web and Android

Both platforms start from the same `main.dart`, providers, screens, models, and services. Flutter compiles that shared widget tree to the Web or Android runtime. Only host configuration and the default API address differ. `kIsWeb` and `defaultTargetPlatform` select a sensible URL, and `--dart-define` can override it without editing source code.

## 20. Improvements With More Time

I would first add authentication, role checks, pagination, sorting, and an audit trail for a multi-user environment. Next I would add production HTTPS/CORS configuration, CI, release signing, accessibility/device-matrix tests, and deployment monitoring. Those changes are useful at production scale but were deliberately excluded from the focused three-day assessment.
