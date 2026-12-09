<p align="center">
  <img src="docs/readme/hero.jpg" width="100%" alt="Orbit. Stay in each other's lives. An app for the friends who moved away.">
</p>

<h2 align="center">Overall winner of the Fall 2026 Cornell App Development Hackathon</h2>

<p align="center">
  <sub>iOS, Android and a Flask backend.</sub>
</p>

<p align="center">
  <a href="#one-friend-start-to-finish">The idea</a> &nbsp;&bull;&nbsp;
  <a href="#how-the-rings-work">The rings</a> &nbsp;&bull;&nbsp;
  <a href="#what-it-does">What it does</a> &nbsp;&bull;&nbsp;
  <a href="#what-we-built">What we built</a> &nbsp;&bull;&nbsp;
  <a href="docs/api.md">API</a> &nbsp;&bull;&nbsp;
  <a href="#hack-challenge-requirements">Requirements</a> &nbsp;&bull;&nbsp;
  <a href="#run-it">Run it</a> &nbsp;&bull;&nbsp;
  <a href="https://youtu.be/PAwnbKKsxuQ">Demo video</a>
</p>

Orbit counts the days since you last connected with each friend and draws it.
Everyone you add sits on a ring around you, and the longer it's been, the
further out they drift. One tap brings someone back, and the app finds the
days you're both home.

<p align="center">
  <img src="docs/readme/orbit.jpg" width="100%" alt="See who's drifting. The orbit with Ethan on the outer ring, a pulse being sent, and the orbit after Ethan moves back in.">
</p>

<p align="center">
  <a href="https://youtu.be/PAwnbKKsxuQ">Watch the demo</a>
</p>

## One friend, start to finish

<p align="center">
  <img src="docs/readme/story.jpg" width="100%" alt="Four screens: Ethan on the outer ring at 21 days, Selena sending him a song, Selena logging a call, and Ethan back on the inner ring.">
</p>

Ethan is at 21 days, so he's on the outer ring and his planet is starting to
lose its shape.

Selena sends him a song with a note. He can't read the note until he says what
he thought of the song.

Later they call, and she logs it. That counts as connecting, so Ethan moves
back to the inner ring.

## The demo account

<p align="center">
  <img src="docs/readme/cast.jpg" width="100%" alt="Selena and the seven friends in her orbit, each shown as a planet with their photo, city, mood and three things from their shelf.">
</p>

Every screenshot here is from one demo account: Selena, with seven friends.
Each friend is a planet. Its shape and colour show their mood, and it flips
over to their photo. All eight are friends of ours, and their shelves are made
up.

## How the rings work

<p align="center">
  <img src="docs/readme/rings.jpg" width="100%" alt="Selena in the middle with Connie and Mabel on the inner ring, Alyssa, Amy and Chris on the middle ring, and Wyatt and Ethan on the outer ring.">
</p>

The server counts the days since you and a friend last connected and names the
ring. Three days or fewer is the inner ring, nine or fewer is the middle, ten
or more is the outside. The apps draw what the server returns.

Only things you both took part in count as connecting.

| What happens | Does it move a friend closer? |
| --- | --- |
| You send a pulse | No. It's one-sided |
| You make a plan | No, not on its own |
| They give a verdict on a capsule you sent | Yes |
| You both answer your pair question | Yes |
| You log a call or a hangout | Yes |

Each friendship also has a check-in goal, 14 days unless you change it. Past
three quarters of it the friend is marked due soon, and past all of it,
drifting.

## What it does

<p align="center">
  <img src="docs/readme/send.jpg" width="100%" alt="Send a song, a book, a game or a show. The search sheet, results with covers, and the capsule ready to send.">
</p>

One search covers music, books, games and shows, with covers from four
catalogs, your own shelf, and what your friends have been adding.

<p align="center">
  <img src="docs/readme/capsule.jpg" width="100%" alt="Seal the note. A capsule from Connie locked, the answer sheet, and the note opened.">
</p>

Whatever you send goes with a note. Three things stay hidden until you've done
your part: a capsule's note, your friend's answer to a pair question, and
everyone else's answers to the weekly group prompt.

<p align="center">
  <img src="docs/readme/friend.jpg" width="100%" alt="A page for each friend. Ethan's, Wyatt's and Chris's pages, with their mood, local time, shelf and the last time you talked.">
</p>

A friend's page has their mood, their local time, what's on their shelf, what
you have in common, and buttons to send, log and plan.

<p align="center">
  <img src="docs/readme/plans.jpg" width="100%" alt="Find the days you're both home. The plans timeline, the new plan sheet, and the plan in the list.">
</p>

Everyone enters the dates they're home. The plans screen lines them up and
puts a plan button on each overlap.

<p align="center">
  <img src="docs/readme/groups.jpg" width="100%" alt="One prompt a week. A group prompt with answers blurred, sending a photo, and the answers unlocked.">
</p>

A group gets one prompt a week, answered with a photo or a voice memo. Past
weeks are kept in an archive.

<p align="center">
  <img src="docs/readme/mood.jpg" width="100%" alt="Say how you're doing. The mood picker, Selena's profile, and her planet on the orbit.">
</p>

You pick one of twenty moods and your planet changes for everyone who has you
in their orbit. The moods fall into five families, each with its own shape and
colour.

## What we built

<p align="center">
  <img src="docs/readme/arch.jpg" width="100%" alt="The iOS and Android apps talk to one Flask API over HTTPS and Socket.IO. The API uses Postgres and four outside catalogs.">
</p>

Everything is in this one repo.

```
backend/   Flask API, Postgres, Socket.IO
ios/       SwiftUI app
android/   Kotlin and Jetpack Compose app
docs/      API spec, README art
```

The apps don't decide which ring a friend is on. The server does, from what the
two of you have done.

| Part | What's there |
| --- | --- |
| **iOS** | SwiftUI, MVVM. Five tabs (system, plans, friends, groups, profile) in [`TabShellView.swift`](ios/App/Views/TabShellView.swift) with a friend page pushed from the orbit, scrolling lists such as [`FriendsView.swift`](ios/App/Views/FriendsView.swift), and networking in [`LiveAPIService.swift`](ios/App/Services/LiveAPIService.swift) with the session kept in the Keychain |
| **Android** | Kotlin, Jetpack Compose, Hilt. Eight screens in [`ui/screens`](android/app/src/main/java/com/appdev/app/ui/screens) connected by Navigation Compose in [`AppNavigation.kt`](android/app/src/main/java/com/appdev/app/ui/navigation/AppNavigation.kt), `LazyColumn` lists in [`FriendsScreen.kt`](android/app/src/main/java/com/appdev/app/ui/screens/FriendsScreen.kt), Retrofit in [`OrbitApiService.kt`](android/app/src/main/java/com/appdev/app/data/remote/OrbitApiService.kt) and a Socket.IO client in [`PulseSocket.kt`](android/app/src/main/java/com/appdev/app/data/remote/PulseSocket.kt) |
| **Backend** | Flask and SQLAlchemy. 46 routes (15 GET, 22 POST, 4 PATCH, 5 DELETE) in [`backend/routes`](backend/routes), 18 related tables in [`db.py`](backend/db.py), 102 tests, and a spec for every route in [`docs/api.md`](docs/api.md). Deployed with Docker, Postgres 17 and Caddy from [`docker-compose.yml`](backend/docker-compose.yml) |
| **Design** | Sketches, flows, a hi-fi prototype and a design system in Figma |

A few details:

- **Rings.** A capsule verdict and a pair question both land in one `events`
  table. The server reads it back with your logged check-ins to place every
  friend, and the orbit, the friends list and a friend's page all use the same
  count.
- **Presence and pulses.** Both go over Socket.IO. You count as here for 45
  seconds after your phone's last heartbeat.
- **Search.** Music from iTunes, books from Open Library, games from RAWG,
  shows from TMDB, behind one route, with results cached in
  Postgres.
- **Hidden content.** Sealed notes and unanswered questions are not filtered
  on the phone. The API doesn't send them.
- **Sessions.** Passwords are bcrypt digests. A session token lasts a day and
  comes with a refresh token. iOS keeps it in the Keychain, and Android
  refreshes it when a call comes back 401.

## API

A successful call returns the data as JSON. A failed one returns
`{"error": "..."}` with a 4xx or 5xx status. The full spec is in
[docs/api.md](docs/api.md).

| Area | Routes | What it covers |
| --- | --- | --- |
| Account and profile | 8 | register, log in, refresh, profile, photo, mood, one-tap check-in |
| Friends and the orbit | 11 | requests, the rings, a friend's page, logged interactions |
| Shelves and sending | 9 | search, shelves, capsules, replies, pair questions |
| Plans | 9 | home dates, overlaps, plans |
| Groups | 7 | groups, weekly prompts, photo and voice answers, episodes |
| Catch up | 2 | the feed |
| Sockets | 4 events | `connect`, `heartbeat`, `presence`, `pulse` |

## Hack Challenge requirements

How Orbit covers each final requirement, and where to find it.

### Android

| Requirement | How Orbit meets it |
| --- | --- |
| At least one clear example of MVVM | [`FriendsViewModel.kt`](android/app/src/main/java/com/appdev/app/viewmodel/FriendsViewModel.kt) keeps the friends list in a `StateFlow` and loads it through `FriendRepository` in `viewModelScope`. [`FriendsScreen.kt`](android/app/src/main/java/com/appdev/app/ui/screens/FriendsScreen.kt) gets it with `hiltViewModel()` and `collectAsStateWithLifecycle()`. Every screen and sheet works the same way, with 18 view models in [`viewmodel/`](android/app/src/main/java/com/appdev/app/viewmodel) |
| 3 fully functional screens | Eight screens in [`ui/screens`](android/app/src/main/java/com/appdev/app/ui/screens): login, system (the orbit), friends, a friend's page, plans, groups, profile and catch up |
| Integration with the backend API | Retrofit in [`OrbitApiService.kt`](android/app/src/main/java/com/appdev/app/data/remote/OrbitApiService.kt) calls our Flask API through the repositories in [`data/repository`](android/app/src/main/java/com/appdev/app/data/repository). Pulses go over Socket.IO in [`PulseSocket.kt`](android/app/src/main/java/com/appdev/app/data/remote/PulseSocket.kt) |

### Backend

| Requirement | How Orbit meets it |
| --- | --- |
| At least 4 routes, including a GET, a POST and a DELETE | 46 routes in [`backend/routes`](backend/routes): 15 GET, 22 POST, 4 PATCH and 5 DELETE. For example `GET /api/orbit/`, `POST /api/sends/` and `DELETE /api/plans/<id>/` |
| At least 2 tables with a relationship between them | 18 tables in [`db.py`](backend/db.py). A friendship links two users and has many logged interactions. Groups and users are many to many through `memberships`. A shelf item belongs to a user and a catalog entry, and has many replies |
| API specification for each route | [`docs/api.md`](docs/api.md) covers every route with a sample request and response, and the four socket events |

### Design

| Requirement | How Orbit meets it |
| --- | --- |
| Low fidelity sketches | In our Figma file, by Hannah Jung |
| Medium fidelity flows | In Figma, for each of the main flows |
| High fidelity prototype | In Figma |
| Design system | In Figma |

### For the grader

- Android, the backend and the API spec are all in this one repo, so there's
  no other repo to link.
- The demo video and every screenshot use the demo account. To load it, run
  `python3 seed_demo.py` in `backend/` and log in as `selena` / `orbit123`.
- The backend has 102 tests: `python3 -m unittest discover tests` in
  `backend/`.

## Design

Designed in Figma, from first sketches to the hi-fi prototype, by Hannah Jung.
Three rules hold it together: one monospaced typeface, in lowercase; a
near-black background with a little grain; and colour only where it means
something, like a friend's mood or a signal fading.

## Why we built it

Group chats from home go quiet after a couple of semesters at college. The
apps we tried for this either nag you with streaks or turn into another feed.
We wanted one that shows the drift and makes it easy to do something about it.

## Run it

```bash
cd backend
pip install -r requirements.txt
python3 seed.py                       # sample data, log in as sam / orbit123
python3 app.py                        # http://localhost:8000
python3 -m unittest discover tests    # 102 tests
```

Then open `ios/` in Xcode, or `android/` in Android Studio, and run. Games and
shows in search need a free `RAWG_API_KEY` and `TMDB_TOKEN`.

For a server, `docker compose up` in `backend/` starts the API with Postgres
17 behind Caddy, which handles HTTPS for whatever `DOMAIN` you set.

## What doesn't work yet

- **Uploads live on the server's disk.** Photos and voice memos are saved to a
  folder, which is fine for a demo and wrong for anything bigger.
- **No notifications.** Nothing reaches you while the app is closed.

## Layout

<details>
<summary>where things live</summary>

```
backend/
  app.py           app setup, blueprints
  db.py            17 models
  routes/          one file per area, 46 routes
  services/        search, storage
  sockets.py       presence and pulses
  seed.py          sample data
  seed_demo.py     the demo account
  tests/           102 tests
ios/App/
  Models/  ViewModels/  Views/  Components/
  Services/        APIService, LiveAPIService, SessionStore, Keychain
  Utils/           Config, Constants, extensions
android/app/src/main/java/com/appdev/app/
  data/            models, Retrofit service, socket, repositories
  di/              Hilt network module
  ui/              screens, components, navigation, theme
  viewmodel/       one view model per screen or sheet
docs/
  api.md           every route, with a request and a response
```

</details>

## Team

<p align="center">
  <img src="docs/readme/team.jpg" width="100%" alt="Matías, Android. Vivian Kahm, backend. Anatoli Monsalve, backend and iOS. Hannah Jung, design.">
</p>

## Credits

Built for the Cornell AppDev Hack Challenge. Catalog data comes from the iTunes Search API, Open Library, RAWG and TMDB.
This product uses the TMDB API but is not endorsed or certified by TMDB.
