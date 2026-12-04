# orbit!

## Backend setup

```bash
cd backend
pip install -r requirements.txt
python3 app.py       # runs on http://localhost:8000
```

Run the tests from the `backend` folder. They use their own in-memory database and never touch yours.

```bash
python3 -m unittest discover tests -v
```

## Database

By default the app uses SQLite at `backend/instance/orbit.db`. If the `DATABASE_URL` environment variable is set, it uses that database instead.

### Fresh local database

- **Empty database:** run `python3 app.py`. On startup, `db.create_all()` creates any tables that don't exist yet.
- **Demo data:** run `python3 seed.py`. ⚠️ **This deletes every table and all data first**, so only run it on a database you don't need. All demo users have the password `orbit123`. Log in as `sam` to see:
  - **Orbit:** dani (2 days ago), ava (new friend, no interactions), theo and sofia are `on_track`. maya (11 days) and kenji (25 days, 30-day goal) are `due_soon`. jordan (21 days) and priya (35 days) are `drifting`.
  - **Upcoming plans:** dinner with dani in 5 days, and movie night with maya with no date. A past coffee with priya is hidden from the dashboard.
  - **Overlaps:** with dani and jordan. zach also overlaps but is left out, because his request is still pending.
  - **Pending requests:** one, from zach.

  All dates are relative to the day you run the seed.

### Updating an existing database (keeps your data)

The orbit and check-in features changed the schema:

| Change | Applied automatically? |
|---|---|
| New table `interactions` | ✅ Yes. `db.create_all()` creates missing tables the next time the app starts. |
| New column `friendships.check_in_days` (`INTEGER`, can be empty) | ❌ No. `db.create_all()` never changes tables that already exist. |

If your database was created before these features, the app fails with `no such column: friendships.check_in_days` until you add the column:

1. Stop the server and back up the database:
   ```bash
   cp instance/orbit.db instance/orbit.db.backup
   ```
2. Add the column. This only adds an empty column and changes no existing rows.
   ```bash
   # SQLite (the default)
   sqlite3 instance/orbit.db "ALTER TABLE friendships ADD COLUMN check_in_days INTEGER;"
   # Postgres (if you use DATABASE_URL)
   psql "$DATABASE_URL" -c "ALTER TABLE friendships ADD COLUMN check_in_days INTEGER;"
   ```
3. Start the app again. The `interactions` table is created automatically.

Existing friendships start with an empty `check_in_days`, which means the default 14-day goal. Don't run `seed.py` to "fix" an existing database, because it deletes everything.

## API specification

### Conventions

- **Auth:** every endpoint below needs `Authorization: Bearer <session_token>`. You get the token from `POST /api/login/` or `POST /api/register/`. A missing or expired token returns `401`.
- **Bodies:** request and response bodies are JSON. A POST or PATCH body must be a JSON object (`{...}`). An empty or malformed body, or one that's a list, string or number, returns `400`.
- **IDs** in request bodies (`catalog_id`, `friend_id`) must be positive whole numbers. `true`, `"1"` and `1.0` are rejected with `400`.
- **Dates:** ISO 8601 `YYYY-MM-DD` strings, for example `"2026-12-20"`.
- **Errors:** every error looks like `{"error": "<message>"}`.

| Code | Meaning |
|---|---|
| 200 | Success (GET, PATCH, DELETE) |
| 201 | Created |
| 400 | Missing or invalid input |
| 401 | Missing or invalid session token |
| 403 | Not allowed (not your resource, or not friends) |
| 404 | Resource not found |
| 409 | Duplicate |

---

### Shelf

A shelf item links you to a row in the shared catalog. Find catalog items with `GET /api/search/?kind=music&q=...` and use the `id` from the results as `catalog_id`. `shelf` is a free-text label, for example `"now"` or `"favorites"`. Each catalog item can appear on your shelf only once.

#### Get my shelf
`GET /api/shelf/`. Newest first.

```json
{
  "items": [
    {
      "id": 4,
      "shelf": "now",
      "item": { "id": 12, "kind": "music", "title": "Pink + White", "subtitle": "Frank Ocean", "image_url": "https://..." },
      "timestamp": 1764790000
    }
  ]
}
```

#### Add to my shelf
`POST /api/shelf/`

```json
{ "catalog_id": 12, "shelf": "now" }
```

Response `201`: the shelf item, in the same shape as above.
Errors: `400` missing or invalid `catalog_id`, or missing `shelf` · `404` catalog item not found · `409` already on your shelf.

#### Move a shelf item
`PATCH /api/shelf/<item_id>/`

```json
{ "shelf": "favorites" }
```

Response `200`: the updated shelf item.
Errors: `400` missing `shelf` · `403` not your item · `404` not found.

#### Remove a shelf item
`DELETE /api/shelf/<item_id>/`

Response `200`: the deleted shelf item.
Errors: `403` not your item · `404` not found.

---

### Plans

A plan is shared between you and one accepted friend. Either person can view, edit or delete it. Creating or editing a plan also adds a `"plan"` moon to the friend page.

#### Get my plans
`GET /api/plans/`. Plans you created or were invited to. Dated plans come first, soonest first. Plans without a date come last.

```json
{
  "plans": [
    {
      "id": 1,
      "creator": { "id": 1, "name": "sam rivera", "username": "sam" },
      "friend": { "id": 2, "name": "dani okafor", "username": "dani" },
      "title": "dinner at the diner",
      "date": "2026-12-22"
    }
  ]
}
```

#### Create a plan
`POST /api/plans/`. `date` is optional.

```json
{ "friend_id": 2, "title": "dinner at the diner", "date": "2026-12-22" }
```

Response `201`: the plan.
Errors: `400` missing or invalid `friend_id`, missing `title`, or an invalid `date` · `403` not accepted friends · `404` user not found.

#### Update a plan
`PATCH /api/plans/<plan_id>/`. Send only the fields you want to change. `"date": null` clears the date.

```json
{ "title": "brunch instead", "date": "2026-12-23" }
```

Response `200`: the updated plan.
Errors: `400` empty `title` or invalid `date` · `403` not your plan · `404` not found.

#### Delete a plan
`DELETE /api/plans/<plan_id>/`

Response `200`: the deleted plan.
Errors: `403` not your plan · `404` not found.

---

### Home dates

The date ranges when you'll be home. Both dates are inclusive, so a one-day visit has the same `start_date` and `end_date`.

#### Get my home dates
`GET /api/home-dates/`. Sorted by `start_date`.

```json
{
  "home_dates": [
    { "id": 3, "user_id": 1, "start_date": "2026-12-18", "end_date": "2027-01-10" }
  ]
}
```

#### Add a home date
`POST /api/home-dates/`

```json
{ "start_date": "2026-12-18", "end_date": "2027-01-10" }
```

Response `201`: the home date.
Errors: `400` missing or invalid dates, or `start_date` after `end_date` · `409` you already added that exact range.

#### Update a home date
`PATCH /api/home-dates/<home_date_id>/`. Send either date or both.

```json
{ "end_date": "2027-01-12" }
```

Response `200`: the updated home date.
Errors: `400` invalid date, or start after end · `403` not yours · `404` not found.

#### Delete a home date
`DELETE /api/home-dates/<home_date_id>/`

Response `200`: the deleted home date.
Errors: `403` not yours · `404` not found.

#### Get overlaps with friends
`GET /api/overlaps/`. For each accepted friend, this returns the soonest upcoming window when you're both home. Overlaps that have already ended are skipped. `days` counts both the first and last day. Sorted by `start_date`. The friend page (`GET /api/users/<id>/`) shows the same window in its `overlap` field.

```json
{
  "overlaps": [
    {
      "friend": { "id": 2, "name": "dani okafor", "username": "dani" },
      "start_date": "2026-12-20",
      "end_date": "2026-12-28",
      "days": 9
    }
  ]
}
```

How it's calculated: for each pair of ranges, `start = max(my_start, their_start)` and `end = min(my_end, their_end)`. The ranges overlap when `start <= end`, and `days = (end - start).days + 1`.

---

### Orbit (drifting friends)

Each accepted friend gets a "how long since we really connected" score. The app uses it to place friends closer or farther away.

**What counts as connecting:**
- A manually logged interaction (see below).
- A friend giving a verdict on something one of you sent.
- A pair question that **both** of you have answered.

Creating or editing plans, pulses and being online don't count. This is separate from the friends list's `signal_days`, which still counts any activity.

**How it's calculated** (whole days):
- `days_since = (now - last_connected) // 1 day`
- `overdue_by = max(0, days_since - check_in_days)`
- `drift_score = days_since / check_in_days`, rounded to 2 decimals

**Status** (default goal is 14 days):

| Status | When |
|---|---|
| `on_track` | Less than 75% of the goal has passed |
| `due_soon` | 75% to 100% of the goal has passed |
| `drifting` | More than the goal has passed |

If you've never connected, `has_interacted` is `false` and `last_connected` is when the friend request was sent. Timestamps are returned in UTC.

#### Get my orbit
`GET /api/orbit/`. Accepted friends only, sorted by `drift_score` with the most drifted first.

```json
{
  "friends": [
    {
      "friendship_id": 4,
      "friend_id": 3,
      "name": "maya chen",
      "username": "maya",
      "mood": "good",
      "last_connected": "2026-11-26T12:00:00+00:00",
      "has_interacted": true,
      "days_since": 7,
      "check_in_days": 14,
      "overdue_by": 0,
      "drift_score": 0.5,
      "status": "on_track"
    }
  ]
}
```

#### Set the check-in goal
`PATCH /api/friendships/<friendship_id>/`. The goal is shared, so either friend can change it for both. Use `friendship_id` from `/api/orbit/`.

```json
{ "check_in_days": 7 }
```

Response `200`:

```json
{ "id": 4, "sender": { "id": 1, "name": "sam rivera", "username": "sam" }, "receiver": { "id": 3, "name": "maya chen", "username": "maya" }, "accepted": true, "timestamp": 1764000000, "check_in_days": 7 }
```

Errors: `400` not a whole number from 1 to 365 · `403` not your friendship, or not accepted yet · `404` not found.

---

### Interactions (manual check-ins)

Log things that happened outside the app. `type` must be `call`, `text`, `facetime`, `visit` or `other`.

#### Log an interaction
`POST /api/friendships/<friendship_id>/interactions/`. `note` is optional.

`occurred_at` is an optional ISO 8601 date and time. Leave it out to use "now". A time with no timezone is read as UTC, so send an offset like `-05:00` for local time. Times in the future are rejected.

```json
{ "type": "call", "note": "Caught up about finals", "occurred_at": "2026-12-03T10:00:00-05:00" }
```

Response `201`:

```json
{
  "id": 12,
  "friendship_id": 4,
  "logger": { "id": 1, "name": "sam rivera", "username": "sam" },
  "type": "call",
  "note": "Caught up about finals",
  "occurred_at": "2026-12-03T15:00:00+00:00"
}
```

Errors: `400` invalid `type`, `note` or `occurred_at`, or a time in the future · `403` not your friendship, or not accepted yet · `404` friendship not found.

#### Get interaction history
`GET /api/friendships/<friendship_id>/interactions/`. Both friends' logs, newest first. Shape: `{"interactions": [ ... ]}`.

Errors: `403` not your friendship, or not accepted yet · `404` not found.

#### Delete an interaction
`DELETE /api/interactions/<interaction_id>/`. Only the person who logged it can delete it. The friend's orbit numbers update right away.

Response `200`: the deleted interaction.
Errors: `403` someone else logged it · `404` not found.

---

### Dashboard

#### Get the home screen
`GET /api/dashboard/`. Everything the home screen needs in one request. Each list is empty (`[]`) when there's nothing to show.

| Key | Contents | Same as |
|---|---|---|
| `orbit` | Every accepted friend with drift info | `GET /api/orbit/` → `friends` |
| `drifting` | Only friends whose status is `drifting`, most drifted first | |
| `overlaps` | Upcoming home-date overlaps | `GET /api/overlaps/` → `overlaps` |
| `upcoming_plans` | Plans dated today or later, soonest first, then plans with no date | `GET /api/plans/` minus past plans |
| `pending_requests` | Friend requests sent to you | `GET /api/friends/` → `requests` |

```json
{
  "orbit": [ { "friendship_id": 4, "friend_id": 3, "name": "maya chen", "status": "drifting", "...": "..." } ],
  "drifting": [ { "friendship_id": 4, "friend_id": 3, "name": "maya chen", "status": "drifting", "...": "..." } ],
  "overlaps": [ { "friend": { "id": 2, "name": "dani okafor", "username": "dani" }, "start_date": "2026-12-20", "end_date": "2026-12-28", "days": 9 } ],
  "upcoming_plans": [ { "id": 1, "creator": { "...": "..." }, "friend": { "...": "..." }, "title": "coffee", "date": "2026-12-21" } ],
  "pending_requests": [ { "id": 10, "sender": { "id": 10, "name": "zach lam", "username": "zach" } } ]
}
```

---

### Example Postman flow

This uses the demo users from `seed.py`, so run it against a database you don't need first (see [Database](#database)). Book search uses Open Library and needs no API key.

1. `POST http://localhost:8000/api/login/` with body `{"username": "sam", "password": "orbit123"}`. Copy `session_token` from the response.
2. In Postman's **Authorization** tab, choose **Bearer Token** and paste the token.
3. `GET /api/search/?kind=book&q=dune`, then copy a result's `id`.
4. `POST /api/shelf/` with `{"catalog_id": <id>, "shelf": "now"}`.
5. `POST /api/plans/` with `{"friend_id": 2, "title": "coffee", "date": "2026-12-21"}`.
6. `POST /api/home-dates/` with `{"start_date": "2026-12-18", "end_date": "2027-01-05"}`. Log in as `dani` (also password `orbit123`) and add an overlapping range, then call `GET /api/overlaps/` as either user.
7. `GET /api/orbit/` and copy a `friendship_id`. Then `POST /api/friendships/<friendship_id>/interactions/` with `{"type": "call", "occurred_at": "2026-11-10T18:00:00"}` and check `GET /api/orbit/` again.
8. `GET /api/dashboard/` to see everything at once.
