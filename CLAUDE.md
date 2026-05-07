# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What is Fizzy?

Fizzy is a kanban-style project management tool by 37signals. Cards move across Boards organized into Columns. See `AGENTS.md` for full domain model documentation.

## Development Commands

```bash
bin/setup              # Install gems, create DB, load schema
bin/dev                # Start dev server at http://app.fizzy.localhost:3006
bin/rails test                                # All unit tests
bin/rails test test/path/to/file_test.rb     # Single test file
bin/rails test:system                         # Capybara/Selenium system tests
bin/ci                                        # Full CI: rubocop, audits, brakeman, tests
```

Login in development: `david@example.com` — passwordless magic link appears in browser console.

To switch database adapters (default is SQLite, also supports MySQL):
```bash
DATABASE_ADAPTER=mysql bin/setup --reset
DATABASE_ADAPTER=mysql bin/ci
```

## Architecture

### Multi-Tenancy

URL path-based: `/{external_account_id}/boards/...`. The `AccountSlug::Extractor` middleware (in `config/initializers/tenanting/account_slug.rb`) strips the account prefix from `PATH_INFO`, moves it to `SCRIPT_NAME`, and sets `Current.account`. Every model has `account_id` for data isolation. Background jobs serialize/restore account context automatically.

### Thread-Local State

`Current` (inherits `ActiveSupport::CurrentAttributes`) carries `session`, `identity`, `user`, and `account` for the request lifecycle. `Current.user` is how you access the acting user throughout the domain layer.

### Authentication

Passwordless magic links by default; passkeys are also supported. Global `Identity` (email-based) maps to `User` records per account. Board-level visibility is controlled via `Access` records; boards can be "all access" or require explicit membership.

### Card Behavior via Concerns

`Card` is composed almost entirely from concerns in `app/models/card/`:

- `Broadcastable` — Turbo Streams real-time UI updates (`broadcasts_refreshes`)
- `Closeable`, `Postponable`, `Not_now` — lifecycle transitions
- `Entropic` / `Stallable` — auto-postponement after inactivity
- `Triageable` — new cards start in triage before entering a column
- `Eventable` — creates `Event` records on significant changes
- `Assignable`, `Taggable`, `Watchable`, `Commentable`, `Readable`, `Pinnable` — collaboration features
- `Searchable` — hooks into sharded full-text search

### Event System

`Event` records drive notifications and webhooks. Call `track_event(:action_name, **particulars)` from a model that includes `Eventable`. Events are created synchronously; webhook deliveries and notifications run via `Event::RelayJob`.

### Real-Time UI

Hotwire (Turbo + Stimulus). `broadcasts_refreshes` on models automatically updates views via Action Cable. Stimulus controllers in `app/javascript/controllers/` — 60+ controllers handle client-side interactivity.

### Background Jobs

Solid Queue (no Redis required). Jobs call into domain model methods — keep job classes shallow. Recurring tasks are defined in `config/recurring.yml`: notifications bundled every 30 min, card auto-postponement hourly.

### Search

16-shard MySQL full-text search. Shard is determined by `CRC32(account_id) % 16`. Search models live in `app/models/search/`. The `Searchable` concern handles index maintenance.

## Testing Patterns

- `test/` uses Minitest with fixtures (not factories)
- Fixtures use deterministic UUIDs so `.first`/`.last` ordering works correctly in tests
- HTTP interactions recorded with VCR (`test/vcr_cassettes/`)
- System tests use Capybara + Selenium (`test/system/`)
- Use `PARALLEL_WORKERS=1 bin/rails test` when parallel execution causes issues

## Coding Conventions

See `STYLE.md` for the full style guide. Key points:

- **Expanded conditionals over guard clauses** — prefer `if/else` to early returns, except at the very start of a method with a trivial guard
- **CRUD controllers** — never add custom actions; introduce a new resource instead (e.g., `resource :closure` not `post :close`)
- **Thin controllers, rich models** — controllers call model methods directly; no service layer unless genuinely warranted
- **Jobs delegate to models** — `perform` should call one model method; use `_later`/`_now` suffix convention
- **Method ordering** — class methods → `public` (initialize first) → `private`; order methods by invocation sequence
- **No `!` for destructive methods** — only use `!` when a counterpart without `!` exists
- **Visibility modifiers** — no blank line after `private`/`protected`; indent content under them
