# wallet-live (Rust)

An investment wallet with a login, a dashboard and an admin API. Axum, SQLx (Postgres), Askama templates. A DIO course project: keep it simple. The README is in Portuguese; keep it that way.

## Map
- `src/app.rs`: router and state. `src/routes/api.rs`: JSON API. `src/routes/frontend.rs`: HTML pages.
- `src/repository.rs`: every SQL query. `src/auth/`: the `User` and `Admin` extractors. `src/error.rs`: `AppError`.
- `migrations/`: SQLx up/down pairs. `templates/`: Askama.

## Rules
- **SQLx checks queries at compile time**, so even `cargo check` needs Postgres running with the migrations applied: `docker compose up -d`, then `sqlx migrate run` (install with `cargo install sqlx-cli`). The app does not apply migrations when it starts, although the README suggests it does.
- Never edit an applied migration: add a new pair.
- Handlers get auth and database access through extractors in their signature, not through middleware.
- Sum money with `fold(0.0, ...)`: an empty `f64` `sum()` gives `-0.0`, which shows as `-0.00`.
- API tests use `#[sqlx::test]` and `insta` snapshots. Accept a changed snapshot only when the change is intended, and say so.
- The admin key in `src/auth/admin.rs` and the `.env` in git are demo values. Never put a real secret there.

## Check
`make check` runs clippy and the tests. The Stop hook of the `house` plugin runs it when the code changed. Without Postgres it reports "not checked": then say so, and do not claim that the code compiles.
