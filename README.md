# MCCI Connect

A local-first Flutter app for Mercy Christian Center International.

* **Nothing personal is stored in the cloud.** Notes, prayer journal, downloaded
  sermons, Bible highlights, the profile and all settings live only on the phone.
* The only thing fetched from the internet is a small public **catalog**: the list
  of sermon links the church posts, and the current Facebook Live link.
* Members do not log in. The **Admin** area is reached by a hidden gesture + PIN.

## Features

| Area | What it does |
|---|---|
| Home | Greeting, live banner, recent sermons, quick links |
| Live | Plays the church Facebook Live **inside the app** (WebView embed) |
| Sermons | Real catalog; pick **audio or video**; stream, download for offline in-app playback, or **save the file to the phone** |
| Bible | Swahili (SUV), NIV and "NKV" (KJV text) — read one version or **two stacked** for comparison; fully offline |
| Give | M-Pesa Paybill **2221118**, account **MCCI#O** (Offering) / **MCCI#T** (Tithe). No STK, no data stored |
| Notebook | Notes saved to phone storage; light/dark mode; Write / Preview / Focus modes |
| Prayer journal | Private prayer list kept on the device |
| Profile | Local-only profile (name, phone, photo), appearance, downloads |
| Admin | Hidden (5 taps on the Home logo) + PIN. Post sermons, set the live link |

## Running

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

### `--dart-define` keys

| Key | Purpose |
|---|---|
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Catalog project (defaults are baked in) |
| `ADMIN_RESET_CODE` | Optional. Lets an admin clear a forgotten PIN |

## Cloud setup (one time)

The catalog needs two public-read tables + admin-gated write functions. Run
[`supabase/migrations/20250831120000_local_first_catalog.sql`](supabase/migrations/20250831120000_local_first_catalog.sql)
in the Supabase SQL editor **after replacing `CHANGE_ME_ADMIN_KEY`** with a long
random string. Give that string to whoever runs the app — they type it once into
the Admin area (it is stored on their device only).

If the migration is not run, the app still works: the Sermons list is empty and
the Live tab shows "not live".

## Bible database

`assets/bibles/bibles.db` is generated from the three raw sources in
`tool/bible_sources/` by:

```bash
python tool/build_bible_db.py
```

It normalises all three into one SQLite file (`translations`, `books`, `verses`).
See `assets/bibles/CREDITS.md` — the NIV and Swahili Union Version texts are under
copyright by their publishers and are bundled for the church's own devotional use;
obtain written permission before distributing publicly, or swap those tables for a
licensed / public-domain text.

## Build

```bash
flutter build apk --release --dart-define-from-file=env.json
```

## Project layout

```
lib/
  core/            theme + shared scopes
  services/        local_store, bible_service, catalog_service,
                   media_download_service, profile_service, admin_gate_service
  presentation/
    main_navigation/  MainShell (IndexedStack — fixes the back button)
    home_screen/  livestream_screen/  sermons/  bible/  giving/
    notebook/  prayer_journal/  profile_screen/  admin/
  widgets/         custom_bottom_bar, ui (shared building blocks)
tool/build_bible_db.py   Bible normaliser
supabase/migrations/     thin catalog schema
```
