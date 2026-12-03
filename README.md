# orbit!

## Backend setup

```bash
cd backend
pip install -r requirements.txt
python3 seed.py      # optional: demo users (password "orbit123")
python3 app.py       # runs on http://localhost:8000
```

Run the tests from the `backend` folder:

```bash
python3 -m unittest discover tests -v
```

## API specification

### Conventions

- **Auth:** every endpoint below needs `Authorization: Bearer <session_token>`. You get the token from `POST /api/login/` or `POST /api/register/`. A missing or expired token returns `401`.
- **Bodies:** request and response bodies are JSON.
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
Errors: `400` missing `catalog_id` or `shelf` · `404` catalog item not found · `409` already on your shelf.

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
Errors: `400` missing `friend_id` or `title`, or an invalid `date` · `403` not accepted friends · `404` user not found.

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

### Example Postman flow

1. `POST http://localhost:8000/api/login/` with body `{"username": "sam", "password": "orbit123"}`. Copy `session_token` from the response.
2. In Postman's **Authorization** tab, choose **Bearer Token** and paste the token.
3. `GET /api/search/?kind=book&q=dune`, then copy a result's `id`.
4. `POST /api/shelf/` with `{"catalog_id": <id>, "shelf": "now"}`.
5. `POST /api/plans/` with `{"friend_id": 2, "title": "coffee", "date": "2026-12-21"}`.
6. `POST /api/home-dates/` with `{"start_date": "2026-12-18", "end_date": "2027-01-05"}`. Log in as `dani` (also password `orbit123`) and add an overlapping range, then call `GET /api/overlaps/` as either user.
