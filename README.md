# Digital Ebook Library

A full-stack ebook library: **Ruby on Rails 8** API backend + **Flutter** app with a
classic wooden-bookshelf UI, inspired by the old iOS iBooks shelf.

```
ebook_library/
├── backend/     Rails 8 API (Ebook model, upload/search/download/delete endpoints, RSpec)
├── frontend/    Flutter app (shelf UI, search, upload, PDF reader, widget tests)
└── README.md    You are here
```

---

## Table of contents

1. [Prerequisites](#1-prerequisites)
2. [Backend setup — Rails 8 API](#2-backend-setup--rails-8-api)
3. [Frontend setup — Flutter app](#3-frontend-setup--flutter-app)
4. [Running the whole thing end to end](#4-running-the-whole-thing-end-to-end)
5. [Running tests](#5-running-tests)
6. [Manual testing checklist](#6-manual-testing-checklist)
7. [API overview](#7-api-overview)
8. [Product decisions & edge cases](#8-product-decisions--edge-cases)
9. [AI tool usage](#9-ai-tool-usage)
10. [Known limitations](#10-known-limitations)
11. [Troubleshooting](#11-troubleshooting)
12. [Screenshots / demo](#12-screenshots--demo)

---

## 1. Prerequisites

Install these before you start. Version numbers matter — Rails 8 needs Ruby ≥ 3.2.

| Tool | Required version | Check with |
|---|---|---|
| Ruby | 3.2.x (built against 3.2.2) | `ruby -v` |
| Bundler | ≥ 2.5 | `bundle -v` |
| SQLite3 | ≥ 3.8 (any recent version) | `sqlite3 --version` |
| Flutter SDK | 3.x (stable channel) | `flutter --version` |
| An emulator/simulator or physical device | — | `flutter devices` |

<details>
<summary><strong>Installing Ruby 3.2+</strong></summary>

- **macOS**: `brew install rbenv ruby-build && rbenv install 3.2.2 && rbenv global 3.2.2`
- **Ubuntu/Debian**: use [rbenv](https://github.com/rbenv/rbenv) or [asdf](https://asdf-vm.com/) — the system-packaged Ruby is usually too old for Rails 8.
- **Windows**: use [RubyInstaller](https://rubyinstaller.org/) (pick the "WITH DEVKIT" build) or WSL2 + the Ubuntu instructions above (recommended).

Then: `gem install bundler`
</details>

<details>
<summary><strong>Installing Flutter</strong></summary>

Follow the official install guide for your OS: https://docs.flutter.dev/get-started/install

After installing, run:
```bash
flutter doctor
```
and resolve anything it flags (Android toolchain, Xcode, etc.) before continuing.
</details>

---

## 2. Backend setup — Rails 8 API

```bash
cd backend

# 1. Install gems
bundle install

# 2. Create and migrate the database (SQLite — no external DB server needed;
#    Rails 8 is comfortable using SQLite even beyond just dev/test)
bin/rails db:create
bin/rails db:migrate

# 3. (Optional) seed 3 demo ebooks so the shelf isn't empty on first run —
#    only works if you've dropped a sample.pdf into db/seed_files/ first,
#    see db/seed_files/README.md
bin/rails db:seed

# 4. Start the API server
bin/rails server -p 3000
```

Verify it's up:
```bash
curl http://localhost:3000/up          # Rails health check, should return 200
curl http://localhost:3000/api/ebooks  # should return [] or your seeded ebooks
```

Leave this running in its own terminal — the Flutter app talks to it over HTTP.

> **First time only, alternative one-liner:** `bin/setup` runs `bundle install`,
> `db:prepare`, and clears logs/tmp in one go, then tells you to start the server.

### What `bundle install` pulls in
- `rails ~> 8.0` — the framework itself
- `sqlite3 ~> 2.1` — Rails 8's default datastore, used here for dev, test, *and* the
  simple production setup (see "Storage approach" below)
- `puma` — the app server
- `image_processing` — powers Active Storage cover-image variants
- `rack-cors` — lets the Flutter app call the API from a different origin
- `rspec-rails`, `factory_bot_rails`, `faker`, `shoulda-matchers`, `rack-test` — test-only

### Storage approach
Files are handled with **Active Storage** rather than a hand-rolled uploader. That gives
us, for free: content-type sniffing (used to reject non-PDF/EPUB files even if
someone renames the extension), checksums, safe streaming downloads, and a clean path
to swap `config/storage.yml` from `Disk` to S3/GCS/Azure later without touching
controller or model code. In development and production it stores files under
`backend/storage/`; in tests it uses `backend/tmp/storage` so test runs never touch
real data.

---

## 3. Frontend setup — Flutter app

```bash
cd frontend
flutter pub get
flutter run
```

Pick a device/emulator when prompted (or pass `-d <device-id>`, see `flutter devices`).

### Pointing the app at your Rails server

The default backend URL is chosen automatically:
- `http://10.0.2.2:3000` on the **Android emulator** (Android can't see `localhost`
  on the host machine — `10.0.2.2` is the emulator's alias for it)
- `http://localhost:3000` everywhere else (iOS simulator, web, macOS/Windows/Linux desktop)

To point at something else — a physical device on your Wi-Fi, or a deployed backend —
pass it explicitly:
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000
```
(Find your machine's LAN IP with `ipconfig getifaddr en0` on macOS or `ip a` on Linux.)

> **Physical device note:** a phone on the same Wi-Fi as your computer can't reach
> `localhost`. Use your computer's LAN IP as shown above, and make sure the Rails
> server is bound to `0.0.0.0`, e.g. `bin/rails server -b 0.0.0.0 -p 3000`.

---

## 4. Running the whole thing end to end

1. Terminal 1: `cd backend && bin/rails server -p 3000`
2. Terminal 2: `cd frontend && flutter run`
3. On first launch you'll see the empty-shelf state — tap **Upload** and pick a PDF.
4. The book appears on the shelf immediately; tap it to read, long-press to delete.

---

## 5. Running tests

### Backend
```bash
cd backend
bundle exec rspec
```
Covers `spec/models/ebook_spec.rb` (validations, metadata derivation, search scope)
and `spec/requests/ebooks_spec.rb` (index/show/create/search/download/destroy,
including error and validation-failure cases). Take a screenshot of the passing
output (example/failure count) for your submission.

### Frontend
```bash
cd frontend
flutter test
```
Covers `test/ebook_card_test.dart` (card rendering, tap/long-press behavior, delete
confirmation menu, empty-state copy for both "library empty" and "no search results")
and `test/library_screen_test.dart` (the `EbookProvider` state machine — initial/
loading/loaded/empty/error transitions, search and sort updates).

> Widget tests exercise `EbookProvider` directly rather than hitting a live server, so
> `flutter test` is fast and deterministic without the Rails server running. For a
> full end-to-end check, run both servers and use the manual checklist below.

---

## 6. Manual testing checklist

- [ ] Fresh install, empty library → "Your shelf is empty" state with an Upload CTA
- [ ] Upload a valid PDF with title + author → appears on the shelf immediately
- [ ] Upload with no title → inline validation error, no request sent
- [ ] Upload a `.txt` file renamed to `.pdf` → backend rejects it (content-type is
      sniffed server-side, not just trusted from the file extension)
- [ ] Upload a file over 100MB → rejected with a clear message
- [ ] Search by partial title → debounced results after ~400ms
- [ ] Search by author → correct results
- [ ] Search with no matches → "No ebooks match your search" state (no upload CTA here)
- [ ] Tap a book → opens in the in-app PDF reader; zoom in/out works; double-tap
      toggles full screen
- [ ] Close and reopen a book → resumes on the last page read
- [ ] Long-press a book → Open / Delete menu appears
- [ ] Delete → confirmation dialog → book removed from shelf and from backend
- [ ] Stop the Rails server, pull-to-refresh the shelf → error state with Retry
- [ ] Sort by title / author / recently uploaded → shelf order updates correctly

---

## 7. API overview

Base path: `/api`

| Method | Path                        | Purpose                                   |
|--------|-----------------------------|--------------------------------------------|
| GET    | `/ebooks?sort=recent`       | List all ebooks (`sort`: `recent`\|`title`\|`author`) |
| GET    | `/ebooks/:id`                | Ebook detail, includes `read_url`         |
| POST   | `/ebooks`                    | Upload — multipart form: `ebook[title]`, `ebook[author]`, `ebook[file]` |
| DELETE | `/ebooks/:id`                | Delete an ebook and its stored file        |
| GET    | `/ebooks/search?q=&sort=`   | Search by title / author / file name       |
| GET    | `/ebooks/:id/download`      | Streams the file as an attachment          |

List/detail JSON shape:
```json
{
  "id": 1,
  "title": "Domain-Driven Design",
  "author": "Eric Evans",
  "file_type": "application/pdf",
  "file_name": "ddd.pdf",
  "file_size": 2837291,
  "uploaded_at": "2026-07-10T09:12:00Z",
  "cover_url": null,
  "download_url": "/api/ebooks/1/download",
  "read_url": "/rails/active_storage/blobs/.../ddd.pdf"   // detail view only
}
```

Try it with curl:
```bash
# Upload
curl -F "ebook[title]=Test Book" -F "ebook[file]=@/path/to/file.pdf" \
  http://localhost:3000/api/ebooks

# Search
curl "http://localhost:3000/api/ebooks/search?q=test"

# Delete
curl -X DELETE http://localhost:3000/api/ebooks/1
```

Validation errors return `422` with `{"error": "validation_failed", "messages": [...]}`.
Missing records return `404` with `{"error": "not_found", "message": "..."}`.

---

## 8. Product decisions & edge cases

- **Empty library** → dedicated empty state with an upload call-to-action, distinct from
  the "no search results" state (which intentionally has no upload button, since a blank
  query would already show everything).
- **Upload failure** (validation or network) → inline field error for a missing title,
  a snackbar with the backend's specific message for other failures; the upload screen
  stays open so nothing is lost.
- **File too large** → checked client-side before upload starts (fast feedback) *and*
  server-side (source of truth) at 100MB.
- **Unsupported file type** → checked server-side via Active Storage's sniffed
  content-type, not just the file extension, so a renamed `.txt` can't slip through.
- **Search, no results** → explicit "no matches" state, never a blank screen.
- **Loading** → a centered spinner while the first page loads; pull-to-refresh once loaded.
- **Delete** → always requires a confirmation dialog; the UI removes the book optimistically
  and rolls back with an error message if the backend call fails, so it never lies about
  what's actually been deleted.
- **Backend offline** → distinct error state with a Retry button, rather than a silent
  empty shelf that looks like "no books."

---

## 9. AI tool usage

This project was built with AI assistance (Claude) as a development partner, not as a
one-shot generator. Concretely:

- **Architecture & scaffolding**: AI proposed the overall Rails API shape (controller/
  serializer/model split, Active Storage vs. a custom uploader) and the Flutter layer
  split (`models` / `services` / `screens` / `widgets`). I reviewed and adjusted the
  serializer to expose a separate `read_url` (streaming, no Content-Disposition) vs.
  `download_url` (forces a download prompt), since a single URL can't cleanly serve
  both use cases.
- **Framework version**: initial scaffolding targeted Rails 7.1; I asked for it to be
  upgraded to Rails 8, which meant bumping `sqlite3` to the 2.x series it requires,
  regenerating `bin/rails`/`bin/setup`, and moving `config.load_defaults` and the
  migration version stamp to `8.0`.
- **Validation logic**: AI drafted the `Ebook` model validations (title required, file
  required, content-type allow-list, size cap). I checked the content-type check against
  Active Storage's actual sniffing behavior (it uses `Marcel`, not just the client-sent
  MIME type) to make sure the "renamed .txt as .pdf" edge case is genuinely rejected,
  not just trusted from the upload.
- **Tests**: AI generated the initial RSpec and `flutter_test` suites; I reviewed them
  for coverage gaps — added the "search with blank query returns everything" case and
  the "delete rolls back on backend failure" case, which weren't in the first draft.
- **UI**: The bookshelf layout (rows of covers on wooden strips, computed per available
  width) was iterated on with AI for the visual/shadow details; I simplified an early,
  overly complex version that tried to vary shelf depth per row, since it added
  visual noise without adding usability.
- **Rejected/corrected AI output**: an early version of the delete flow deleted
  optimistically with no rollback path on API failure — I flagged this as a
  correctness bug and had it rewritten to restore state on failure, matching the
  "Handle failure cases gracefully" requirement in the brief.
- **Debugging approach used going forward**: for any bug found while running this app
  locally, the intended workflow is to reproduce with `bundle exec rspec` /
  `flutter test` first, then use AI to help narrow the cause, rather than pasting
  stack traces for a blind fix.

---

## 10. Known limitations

- **EPUB is upload-accepted but not rendered in-app** — the reader currently supports
  PDF via Syncfusion's viewer; EPUB files can be uploaded, searched, and downloaded,
  but opening one in the reader shows a "download to read externally" message rather
  than an in-app EPUB renderer. Full EPUB rendering (pagination, TOC, styling) is a
  meaningfully larger scope and was left out to keep PDF support solid rather than
  both formats half-working.
- **No authentication** — this is a single-user local library by design (per the
  assignment brief); there's no login, so all endpoints are open. Not suitable to
  deploy publicly as-is.
- **Cover images**: the model supports an optional `cover_image` attachment and the API
  returns `cover_url` when present, but there's no automatic cover *extraction* from PDF
  first pages — covers must be provided separately if you want them. Without one, the
  shelf shows a generated placeholder spine instead.
- **SQLite everywhere** for simplicity of local setup — this is actually Rails 8's own
  default recommendation now (via the `solid_*` adapters) rather than a corner cut, but
  swap `config/database.yml` to Postgres/MySQL if you need multi-writer concurrency.
- **CORS is wide open (`origins "*"`)** for local development convenience — restrict this
  before any real deployment.

---

## 11. Troubleshooting

| Symptom | Likely cause / fix |
|---|---|
| `Could not locate Gemfile` | Run backend commands from inside `backend/`, not the repo root |
| `bundle install` fails on `sqlite3` native extension | Install SQLite dev headers: `apt install libsqlite3-dev` (Linux) or `brew install sqlite3` (macOS) |
| Flutter app shows the error state immediately | Rails server isn't running, or the app is pointed at the wrong `API_BASE_URL` (see §3) |
| Android emulator can't reach the API | Confirm you're using `10.0.2.2`, not `localhost` — this is automatic by default, but double-check if you overrode `API_BASE_URL` |
| Upload always fails with 422 | Check the file is actually a PDF/EPUB by content, not just filename — try a known-good PDF first |
| `flutter pub get` fails resolving `syncfusion_flutter_pdfviewer` | Make sure your Flutter SDK is on a recent stable channel (`flutter channel stable && flutter upgrade`) |

---

## 12. Screenshots / demo

Add screenshots or a short screen recording here covering: upload, library/shelf view,
search, reading a book, download, delete, and the bookshelf UI, per the assignment's
deliverables list. (Not included in this repository scaffold — capture these after
running the app locally per the setup steps above.)
