# Upscale Leads: Interview Questions

## 1. Why did you use one Flutter project for Web and Android?

Flutter lets the models, state, API client, validation, and most widgets be shared. The lead page changes its layout at a width breakpoint, so the desktop and mobile experiences are appropriate without creating separate applications.

## 2. How does the responsive layout work?

`LeadsScreen` uses `LayoutBuilder`. At 860 logical pixels or wider it renders a table-inspired list and desktop header action; below that it renders cards and a floating action button. The toolbar also changes from a row to stacked controls.

## 3. Why did you choose Riverpod?

Riverpod separates server state and actions from widgets, supports dependency overrides in tests, and has explicit lifecycle handling. One `NotifierProvider` is enough here, so it improves testability without adding a complex architecture.

## 4. What is stored in `LeadsState`?

It stores the displayed leads, loading flag, search term, optional status filter, and friendly error message. It is immutable; the controller publishes a new value through `copyWith` when something changes.

## 5. Why are HTTP calls not made directly from widgets?

`LeadsApiService` owns URL construction, JSON, expected status codes, timeouts, and error conversion. Widgets only express user intent. That avoids duplication and lets tests replace the HTTP client.

## 6. How does search debouncing work?

The screen starts a 350 ms `Timer` when text changes and cancels the prior timer. Only after typing pauses does it update Riverpod, which sends the search query to the API.

## 7. Is search performed on the client or server?

On the server. Flutter sends `search` and optional `status` query parameters. EF Core applies `LIKE` to `Name` and `Company`, then applies the enum filter. This keeps the API behavior reusable and scales better than downloading every row for filtering.

## 8. What is REST in the context of this project?

Leads are resources under `/api/leads`. GET reads, POST creates, PUT updates, and DELETE removes. Requests are stateless and exchange JSON representations using standard HTTP status codes.

## 9. Why does POST return 201 instead of 200?

`201 Created` states that a new resource was created. `CreatedAtAction` also produces a location pointing to `GET /api/leads/{id}`. A normal successful read or update returns 200.

## 10. Why does DELETE return 204?

The deletion succeeded but there is no response model to return. `204 No Content` communicates exactly that. A missing ID instead returns 404.

## 11. How is server-side validation implemented?

The `LeadRequest` DTO uses data annotations for required fields, length limits, email format, and phone format. Nullable `LeadStatus` plus `[Required]` ensures status is supplied, and the JSON enum converter rejects unsupported text. `[ApiController]` automatically returns validation problem details.

## 12. Why validate in Flutter and ASP.NET?

Flutter validation gives fast feedback, but it cannot be trusted because another client can call the API. Server validation protects the data. Both layers use matching practical rules, while the API remains authoritative.

## 13. What is dependency injection doing here?

`Program.cs` registers `LeadsDbContext`. ASP.NET Core constructs a scoped instance for each request and passes it into `LeadsController`. Riverpod performs a similar role on the client by providing the API service to the state controller.

## 14. What is a class in this project?

A class is a blueprint combining data and behavior. `Lead` is a C# entity class, `LeadsApiService` is a Dart service class, and `LeadsController` is a Dart state-management class.

## 15. Do you use interfaces?

The application mainly relies on framework contracts such as ASP.NET controller and EF Core types rather than adding a one-implementation custom interface. Tests replace the API boundary through Riverpod and `http.Client`. I would introduce an application-specific interface when there are multiple implementations or a boundary that clearly benefits from it, not only to add ceremony.

## 16. What abstraction is useful in this codebase?

The API service abstracts transport details from UI state, DTOs abstract the HTTP contract from database storage, and EF Core abstracts SQL operations. Each abstraction has a concrete reason: change isolation, validation, or testability.

## 17. What is the difference between public and private members here?

Public members form an API other code can use, such as `getLeads`. Dart names starting with `_`, such as `_client`, are library-private implementation details. C# `private` helpers such as `NormalizeOptional` cannot be called outside their class. Keeping internals private reduces accidental coupling.

## 18. Why are the API client's fields private?

`_client` and `_baseUrl` should only be controlled through the constructor and service methods. If widgets could mutate them, requests could change unpredictably. Encapsulation protects the service's invariants and keeps its public surface small.

## 19. What static fields are used and why?

`LeadsApiService._timeout` and `_jsonHeaders` are `static const` because every service instance uses the same immutable values. They are allocated once conceptually and cannot depend on one lead or one request. In C#, mapping and seeding helpers are static because they hold no per-instance state.

## 20. Why use Entity Framework Core?

EF Core provides typed LINQ queries, migration-based schema management, change tracking, parameterized SQL, and async persistence. It removes repetitive SQL while the generated migration keeps the database structure reviewable.

## 21. Why use SQLite?

It provides real durable storage in one file with no service or credentials. That is ideal for an evaluator and realistic for a small internal assessment. A larger concurrent production deployment might move to PostgreSQL or SQL Server.

## 22. What does `AsNoTracking` do?

It tells EF Core that read-only query results do not need change tracking. The list and get-by-ID endpoints only serialize records, so this reduces unnecessary memory and tracking work.

## 23. What is an EF Core migration?

A migration is a versioned description of schema changes. The committed initial migration creates the Leads table and indexes. Startup calls `MigrateAsync`, so a fresh reviewer database is created consistently.

## 24. How is the database seeded safely?

After migration, `DbSeeder` checks whether any lead exists. It inserts eight fictional leads only when the table is empty, so restarting the API does not duplicate seed data or overwrite user changes.

## 25. How does async/await help this application?

Network and disk operations wait on external work. `await` keeps code readable while allowing the Flutter UI and ASP.NET request threads to remain responsive. Operations return `Future` in Dart and `Task` in C#.

## 26. How are DTOs different from the `Lead` entity?

`Lead` is the database model. `LeadRequest` contains only fields callers may set and owns input validation. `LeadDto` is the response shape. This stops clients from supplying IDs or audit timestamps and avoids exposing persistence decisions by accident.

## 27. What is CORS and why is it configured?

CORS is a browser security mechanism for cross-origin calls. Flutter Web and the API use different localhost ports during development, so the API allows local origins, methods, and headers. For production I would restrict the policy to the deployed frontend origin.

## 28. How are API failures shown to the user?

The service turns timeouts, connectivity problems, validation details, malformed JSON, and missing records into safe messages. The list shows either a retry state or an inline error; the form remains open and displays a saving error. Raw exception text is not exposed.

## 29. How is deletion protected?

The delete icon first opens a dialog naming the lead and warning that deletion cannot be undone. Only the destructive dialog button calls the Riverpod delete action. A successful response reloads the list and shows a SnackBar.

## 30. What tradeoffs did you make for the assessment scope?

I used a direct controller-to-DbContext path because the business rules are small, one Riverpod controller instead of multiple domain layers, and SQLite instead of infrastructure that needs deployment. I omitted authentication, pagination, and cloud configuration because they would dilute the core CRUD, validation, responsiveness, and testing goals.

## 31. How did you test the project?

The backend integration suite starts the real ASP.NET pipeline with an in-memory SQLite database and tests list, get, CRUD, search, filter, validation, 404s, combined queries, and Swagger. Flutter tests cover JSON models, API requests, responsive widgets, the full add/search/filter/edit/delete flow, validation, confirmation behavior, and deterministic Web/mobile screenshots.

## 32. What would you change before production?

I would add authentication and authorization, production HTTPS and restricted CORS, pagination and sorting, concurrency handling, audit logs, telemetry, CI/CD, release signing, and broader accessibility and real-device testing.
