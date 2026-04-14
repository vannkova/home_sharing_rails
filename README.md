# Home Sharing (Rails)

Rails port of the React PoC in `../home_sharing_platform/`. Hotwire + Stimulus + Tailwind + Postgres.

## Local dev (recommended — single command)

```bash
docker compose up
```

Starts Postgres + Rails + esbuild watcher + Tailwind watcher in containers. On first run it builds the image, creates the DB, runs migrations, and seeds demo data. Edits to `app/`, `config/`, etc. propagate live (code is bind-mounted).

Open http://localhost:3000. Stop with `Ctrl-C`. `docker compose down -v` wipes the DB volume for a clean slate.

## Local dev (without Docker)

```bash
bundle install
yarn install
bin/rails db:prepare
bin/rails db:seed
bin/dev                # starts rails + esbuild + tailwind watchers
```

Requires local Ruby 3.4, Node 20, and a running Postgres reachable with the credentials in `config/database.yml`.

## Demo accounts (password: `password123`)

Homeowners:
- `sarah@example.com`
- `james@example.com`

Guests:
- `emma@example.com`
- `michael@example.com`
- `lisa@example.com`
- `david@example.com`

## Demo invitation URLs

- `/invitations/inv-abc123` (Mountain Cabin, Sarah → Emma)
- `/invitations/inv-def456` (Beach House, Sarah → Michael)
- `/invitations/inv-ghi789` (City Apartment, James → Lisa)

## Deploy to Railway

1. Create a Railway project and link this repo.
2. Add the Postgres plugin — `DATABASE_URL` is injected automatically.
3. Set `SECRET_KEY_BASE` (generate with `bin/rails secret`).
4. Railway reads `railway.json` — builds via Dockerfile and runs `db:prepare && db:seed` before starting the server.
5. Visit the generated URL; log in with any demo account.

## Known limitations

- No email delivery (no SMTP). No password reset; forgotten passwords require a new account.
- Invitations are delivered manually — the homeowner copies the link after creating the invitation.
- Images are external URLs (no uploads in this PoC).
- No background jobs.
