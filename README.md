# Rewards Redemption API

A production-grade RESTful API for rewards redemption.

---

## Technology Stack

| Concern         | Technology                     |
| --------------- | ------------------------------ |
| Language        | Ruby 3.4.3                     |
| Framework       | Rails 8.0.2 (API mode)         |
| Database        | SQLite 3                       |
| Authentication  | Devise + JWT (custom encoding) |
| Background Jobs | SolidQueue (Rails 8 native)    |
| Pagination      | Pagy                           |
| Testing         | RSpec, FactoryBot, Faker       |

## Environment Setup

From the root of the folder run to install gems

```bash
bundle install
```

### Database Setup

```bash
rails db:drop db:create db:migrate
```

### seeding

```bash
rails db:seed
```

Sedding creates 4 users, an admin and 1 locked user.

Admin user - `admin@example.com`

user 1 - 4 - `user<number>@example.com` e.g `user1@example.com`

locked user - `locked@example.com`

All passwords can be found in `seed.rb` file

Creates 4 Categories and 13 rewards

## Running the Application

### Start the Rails API server

```bash
rails s -p 3001
```

The API is available at `http://127.0.0.1:3001`.

### Health check

```bash
curl http://127.0.0.1:3001/up
# → 200 OK
```

## Running Tests

```bash
# Full test suite
bundle exec rspec

# With documentation output (shows each test name)
bundle exec rspec --format documentation

# Single file
bundle exec rspec spec/services/redemptions/create_service_spec.rb
```

## API Reference

All endpoints are prefixed with `/api/v1`. Protected endpoints require `Authorization: Bearer <token>` header.

### Authentication

| Method | Endpoint                | Auth     | Description                |
| ------ | ----------------------- | -------- | -------------------------- |
| POST   | `/api/v1/auth/register` | Public   | Create a new account       |
| POST   | `/api/v1/auth/sign_in`  | Public   | Sign in, returns JWT token |
| DELETE | `/api/v1/auth/sign_out` | Required | Invalidate JWT (denylist)  |

you can run `rails routes` to see all routes available in the application

## Background Jobs & Async Processing

### Why async fulfillment

The HTTP response to the client is returned immediately after the transaction commits. Fulfillment like emails and notifications can be added which is decoupled into a background job. This keeps the redemption endpoint fast and prevents third-party latency or failures from failing the user's request.

### `RedemptionFulfillmentJob`

```
Job enqueued after transaction commit
         │
         ▼
SolidQueue picks up the job
         │
         ├── Finds redemption by ID
         ├── Guards against double-processing (idempotency: return if already completed)
         ├── Opens a new transaction
         ├── Performs fulfillment work (email, external API call, etc.)
         ├── Updates redemption.status → :completed
         ├── Sets redemption.processed_at = Time.current
         └── Commits
```

**Retry behaviour**: The job is configured with `retry_on StandardError, wait: :polynomially_longer, attempts: 3`. Failures wait 1s, 8s, 27s between retries (polynomial backoff). After 3 failures, the redemption is marked `:failed` with a `failure_reason` and the error is logged. A `:failed` redemption can be reversed by creating a compensating ledger entry and refunding the points.

**Queue**: The job runs on the `redemptions` queue, isolating it from other job types.

---

## Things missing

- Ways for users to reverse redemption
- Ways for users to top-up points
- No dead-letter handling - failed jobs after 3 attempts just disappear
- No use of json serializer
