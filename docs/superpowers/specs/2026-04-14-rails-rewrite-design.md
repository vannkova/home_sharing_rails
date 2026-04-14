# Home Sharing Platform — Rails Rewrite Design

**Date:** 2026-04-14
**Source:** React/TypeScript PoC in `../home_sharing_platform/`
**Target:** Ruby on Rails monolith deployed to Railway

## 1. Goals and non-goals

**Goal:** Full feature-parity port of the PoC to a Rails + Hotwire + Stimulus stack persisting to Postgres, deployable to Railway via Docker, with demo data seeded on first boot.

**In scope:**

- Public marketing pages (Landing, HowItWorks, Pricing, About, Concierge, CancellationPolicy)
- Auth: sign up, sign in, sign out, invitation landing
- Homeowner dashboard: properties CRUD, invitations, bookings review
- Guest dashboard: explore map, property detail, request booking, my bookings
- Settings (shared)
- Dark/light equivalents — `modern` and `luxury` themes toggled via `data-theme` on `<html>`
- English-only interface
- Demo data (12 properties, 2 homeowners, 4 guests, 9 bookings, 3 invitations)
- Docker + Railway deployment

**Out of scope (for this spec):**

- Email delivery of any kind (no SMTP, no verification, no password reset, no mailers)
- Payments / billing
- Real image upload — images are stored as URL strings
- Background jobs (no Sidekiq, no Redis)
- I18n / localization
- Reviews, messaging, wishlists, notifications
- Admin panel

## 2. Stack

| Layer           | Choice                                  |
| --------------- | --------------------------------------- |
| Language        | Ruby 3.3                                |
| Framework       | Rails 7.2                               |
| Database        | Postgres 16                             |
| JS bundling     | ESBuild via `jsbundling-rails`          |
| CSS             | Tailwind 3.x via `tailwindcss-rails`    |
| Front-end       | Hotwire (Turbo + Stimulus)              |
| Auth            | Devise (database_authenticatable, registerable, rememberable, validatable) |
| Map             | Leaflet 1.9 + OpenStreetMap tiles       |
| Testing         | RSpec + FactoryBot (minimum coverage)   |
| Containerization| Docker (multi-stage)                    |
| Hosting         | Railway                                 |

**Deliberately excluded:** `:confirmable`, `:recoverable`, `:invitable` Devise modules (no email). `devise_invitable` is NOT used — invitation is a first-class app model with UI-delivered links.

## 3. Domain model

### 3.1 Users

Single `User` table with **two independent role flags** so one account can act as both homeowner and guest:

```ruby
class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :rememberable, :validatable

  has_many :owned_properties, class_name: "Property", foreign_key: :owner_id, dependent: :destroy
  has_many :bookings_as_guest, class_name: "Booking", foreign_key: :guest_id, dependent: :destroy
  has_many :issued_invitations, class_name: "Invitation", foreign_key: :inviter_id, dependent: :destroy

  # columns: email, encrypted_password, name, homeowner:boolean, guest:boolean, avatar:string (2-letter initials)
  validates :name, presence: true
  validate :at_least_one_role

  def at_least_one_role
    errors.add(:base, "Must be homeowner, guest, or both") unless homeowner? || guest?
  end
end
```

Signup form asks: "I want to… (host properties / book stays / both)" — at least one checkbox required.

### 3.2 Property

```
properties
├── id (bigint)
├── owner_id → users
├── name, location, property_type, description, access_info, wifi_password, emergency_contact
├── beds:integer, baths:integer, max_guests:integer
├── image_url:string
├── lat:decimal(10,6), lng:decimal(10,6)
├── amenities:text[]              (Postgres array)
├── house_rules:text[]
├── departure_instructions:text[]
├── timestamps
```

`guestCount` and `upcomingStays` from the PoC are **computed**, not stored — derived from `bookings` relation.

### 3.3 ServiceContact

```
service_contacts: id, property_id → properties, role, name, phone
```

`has_many :service_contacts, dependent: :destroy` on Property.

### 3.4 Booking

```
bookings
├── id
├── property_id → properties
├── guest_id → users
├── check_in:date, check_out:date
├── guests:integer
├── status:integer (enum)         confirmed=0, pending=1, declined=2, cancelled=3
├── message:text
├── waiver_accepted:boolean
├── invitation_id:bigint NULL → invitations   (set if born from invitation)
├── timestamps
```

Validations: `check_out > check_in`, `guests <= property.max_guests`, no overlap with other `confirmed` bookings on the same property.

### 3.5 Invitation

```
invitations
├── id
├── token:string (unique, URL-safe, 16 bytes)
├── property_id → properties
├── inviter_id → users            (homeowner issuing)
├── guest_email:string            (informational — pre-fills signup)
├── guest_name:string
├── message:text
├── from_date:date, to_date:date  (suggested dates; editable on accept)
├── status:integer (enum)         pending=0, accepted=1, revoked=2
├── accepted_booking_id:bigint NULL
├── timestamps
```

Token generated via `SecureRandom.urlsafe_base64(16)` in a `before_validation on: :create` callback. Lookup path is `/invitations/:token` (not `:id`).

## 4. Authentication and authorization

### 4.1 Devise config

- No `:confirmable` — new users are active immediately.
- No `:recoverable` — no password reset (no email transport). Document as a known limitation in README; users who forget passwords need a new account.
- `:rememberable` enabled so sessions survive.
- Minimum password length: 8.

### 4.2 Authorization

Plain `before_action` filters, no Pundit:

- `Homeowner::BaseController` — `before_action :require_homeowner` (`current_user.homeowner?`).
- `Guest::BaseController` — `before_action :require_guest`.
- Ownership check on property-scoped actions: `current_user.owned_properties.find(params[:property_id])` — raises 404 on mismatch, which is the right default.
- Guest can only view their own bookings; homeowner sees bookings for their own properties.

## 5. Routing

```ruby
Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "registrations" }

  # Public
  root "public/pages#landing"
  get "/how-it-works",        to: "public/pages#how_it_works"
  get "/pricing",             to: "public/pages#pricing"
  get "/about",               to: "public/pages#about"
  get "/concierge",           to: "public/pages#concierge"
  get "/cancellation-policy", to: "public/pages#cancellation_policy"

  # Invitation landing (token-based, public)
  get "/invitations/:token",  to: "invitations#show",   as: :invitation
  post "/invitations/:token/accept", to: "invitations#accept", as: :accept_invitation

  # Homeowner
  namespace :homeowner, path: "dashboard" do
    root "dashboard#index", as: :root
    resources :properties do
      resources :invitations, only: [:new, :create]
    end
    resources :bookings, only: [:index, :update]  # update = confirm/decline
  end

  # Guest
  namespace :guest do
    root "dashboard#index", as: :root
    get "/explore", to: "explore#index"
    resources :properties, only: [:show] do
      resources :bookings, only: [:new, :create]
    end
    resources :bookings, only: [:index, :update]  # update = cancel
  end

  get  "/settings", to: "settings#show"
  patch "/settings", to: "settings#update"
end
```

## 6. Booking and invitation flows

### 6.1 Open booking (hybrid B)

1. Guest browses `/guest/explore` (map + list of all properties).
2. Opens `/guest/properties/:id` — detail page with booked-dates calendar.
3. Submits "Request booking" form (dates, guests, message, waiver checkbox).
4. Booking created with `status=pending`.
5. Homeowner sees it under `/dashboard/bookings` (pending tab) and clicks Confirm or Decline.
6. Guest sees status change under `/guest/bookings` (no email; they refresh the page).

### 6.2 Invitation shortcut

1. Homeowner on `/dashboard/properties/:id` clicks "Invite guest" → form (email, name, message, dates).
2. Invitation created; page shows copyable link `https://app.example/invitations/<token>` via `clipboard` Stimulus controller.
3. Homeowner pastes the link into any channel (Telegram, SMS, etc).
4. Recipient opens link:
   - Not logged in → lands on welcome page with property preview and "Sign up / Sign in" CTAs; token preserved via `?invitation_token=` on auth pages. After auth, redirected back to invitation page and invitation bound to that user's `guest` role (role auto-added if missing).
   - Logged in → sees "Accept invitation" button, which opens the booking form pre-filled with invitation dates (editable).
5. On accept: Booking created with `status=confirmed` (invitation implies owner consent), Invitation marked `accepted`, `accepted_booking_id` set.
6. Invitation with `status=pending` can be revoked by homeowner; accepted ones cannot.

## 7. Views and front-end

### 7.1 Layouts

- `layouts/application.html.erb` — public + auth pages; includes header/footer mirroring PoC.
- `layouts/dashboard.html.erb` — sidebar + topbar for both homeowner and guest dashboards (sidebar content branches on role).

Both layouts set `<html data-theme="<%= current_theme %>">` where `current_theme` reads the `theme` cookie (default `modern`).

### 7.2 Turbo Frames

- Booking request form submission → Turbo Frame swap for inline confirmation.
- Homeowner Accept/Decline on booking → Turbo Frame updates the row in-place.
- Invitation revoke → Turbo Frame updates badge.

No Turbo Streams / broadcasts needed (no real-time).

### 7.3 Stimulus controllers

| Controller    | Purpose                                                       |
| ------------- | ------------------------------------------------------------- |
| `theme`       | Toggle `data-theme` on `<html>`, persist to `theme` cookie    |
| `map`         | Init Leaflet, render markers from JSON in `data-map-properties-value`, popup → link to property |
| `date-range`  | Pair of `<input type=date>` with check-out ≥ check-in guard and booked-date highlighting (read booked ranges from `data-*`) |
| `clipboard`   | Copy invitation URL to clipboard and show "Copied!" flash     |
| `calendar`    | Render month grid on property page with confirmed bookings shaded |

Leaflet + its CSS imported in `app/javascript/application.js` and `app/assets/stylesheets/application.tailwind.css`.

### 7.4 Theming

`application.tailwind.css` declares CSS variables for each theme:

```css
:root[data-theme="modern"] { --bg: #f8fafc; --fg: #0f172a; --accent: #2563eb; /* … */ }
:root[data-theme="luxury"] { --bg: #0b0b0d; --fg: #f5ecd7; --accent: #c9a24b; /* … */ }
```

Tailwind consumes them via arbitrary values (`bg-[var(--bg)]`) or a `@layer base` block with semantic utilities. Views use theme-agnostic classes only; per-theme variants (e.g., serif headings for luxury) use `data-[theme=luxury]:*` variant.

## 8. Seeds

`db/seeds.rb` is idempotent (`User.find_or_create_by!(email: …)`). Password for every demo user: `password123`. Documented in `README.md`. Seeded records mirror PoC data exactly:

- 2 homeowners: `sarah@example.com`, `james@example.com`
- 4 guests: `emma@example.com`, `michael@example.com`, `lisa@example.com`, `david@example.com`
- 12 properties (from `src/data/properties.ts`) with Unsplash image URLs preserved
- 9 bookings (from `src/data/bookings.ts`)
- 3 invitations (from `src/data/invitations.ts`) — tokens preserved so PoC URLs keep working

Seeds run automatically on first boot in production via a release step (see §10).

## 9. Testing

Minimum viable coverage with RSpec:

- **Model specs:** validations for User (role presence), Booking (date order, capacity, overlap), Invitation (token uniqueness).
- **Request specs:** two critical-path tests
  1. Invitation → signup → auto-confirmed booking.
  2. Open booking request → homeowner confirms → guest sees confirmed.
- No system/Capybara tests in this iteration.

FactoryBot factories for every model. `spec/rails_helper.rb` uses `DatabaseCleaner` with truncation between tests.

## 10. Docker and Railway deployment

### 10.1 Dockerfile

Multi-stage build:

1. **base** — `ruby:3.3-slim` with build-essential, libpq-dev, nodejs, postgres-client.
2. **deps** — install gems into `/bundle` and npm deps into `/app/node_modules`.
3. **assets** — `SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile` (runs `javascript:build` and `css:build`; Rails 7.2 accepts the dummy flag so no real secret is needed at build time).
4. **runtime** — slim image copying only gems, node_modules, precompiled `public/assets`, and `app/`. Runs `bin/rails server -b 0.0.0.0 -p $PORT`.

### 10.2 docker-compose.yml (dev)

```yaml
services:
  db:
    image: postgres:16
    environment: { POSTGRES_PASSWORD: postgres }
    volumes: [ "pgdata:/var/lib/postgresql/data" ]
    ports: [ "5432:5432" ]
  web:
    build: .
    command: bin/dev        # foreman: rails + esbuild --watch + tailwind --watch
    depends_on: [ db ]
    environment:
      DATABASE_URL: postgres://postgres:postgres@db:5432/home_sharing_dev
    ports: [ "3000:3000" ]
    volumes: [ ".:/app" ]
volumes: { pgdata: {} }
```

### 10.3 Railway config

`railway.json` defines:

- Build: Dockerfile.
- Deploy:
  - `preDeployCommand`: `bin/rails db:prepare db:seed` — creates schema if empty, runs migrations, seeds. Seeds are idempotent so reruns are safe.
  - `startCommand`: `bin/rails server -b 0.0.0.0 -p $PORT`.
  - `healthcheckPath`: `/up` (Rails 7.2 default).
- ENV (set in Railway UI):
  - `DATABASE_URL` — provided by Railway Postgres plugin.
  - `RAILS_MASTER_KEY` — from `config/master.key`.
  - `RAILS_ENV=production`.
  - `RAILS_LOG_TO_STDOUT=true`.
  - `RAILS_SERVE_STATIC_FILES=true`.
  - `SECRET_KEY_BASE` — generated once, set manually.

### 10.4 Assets

Precompiled into `public/assets/` at build time. No CDN — Rails serves them. Leaflet's CSS is imported from npm; its PNG marker icons are copied to `public/` via a small `rake assets:leaflet_icons` task (or `leaflet.Icon.Default.imagePath = '/leaflet/'` after copying).

## 11. Project structure

```
home_sharing_rails/
├── Dockerfile
├── docker-compose.yml
├── railway.json
├── Procfile.dev             # rails/esbuild/tailwind watchers for bin/dev
├── Gemfile
├── package.json
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb
│   │   ├── registrations_controller.rb          # Devise override — supports invitation_token + role flags
│   │   ├── invitations_controller.rb            # public landing on /invitations/:token
│   │   ├── settings_controller.rb
│   │   ├── public/pages_controller.rb
│   │   ├── homeowner/
│   │   │   ├── base_controller.rb
│   │   │   ├── dashboard_controller.rb
│   │   │   ├── properties_controller.rb
│   │   │   ├── invitations_controller.rb
│   │   │   └── bookings_controller.rb
│   │   └── guest/
│   │       ├── base_controller.rb
│   │       ├── dashboard_controller.rb
│   │       ├── explore_controller.rb
│   │       ├── properties_controller.rb
│   │       └── bookings_controller.rb
│   ├── models/ (User, Property, ServiceContact, Booking, Invitation)
│   ├── views/ (mirrors controller tree; ERB + Turbo Frames)
│   ├── javascript/
│   │   ├── application.js
│   │   └── controllers/ (theme_controller.js, map_controller.js, …)
│   └── assets/stylesheets/application.tailwind.css
├── config/
│   ├── routes.rb
│   ├── database.yml
│   └── initializers/devise.rb
├── db/
│   ├── migrate/
│   └── seeds.rb
├── docs/superpowers/specs/2026-04-14-rails-rewrite-design.md
└── spec/
    ├── factories/
    ├── models/
    └── requests/
```

## 12. Known limitations

- **No password reset.** Since email is disabled, a user who forgets their password must create a new account. Fine for PoC; flagged for future work.
- **No email notifications.** Homeowners check `/dashboard/bookings` to see new requests; guests refresh to see status changes.
- **Images are external URLs.** If Unsplash rotates or removes an image, it 404s. Replacing with Active Storage + a cloud bucket is a follow-up task.
- **Invitation delivery is manual.** Homeowner copies the link and sends it out-of-band.
- **No rate limiting.** Production hardening (Rack::Attack etc.) deferred.

## 13. Success criteria

1. `docker compose up` from a fresh clone yields a working app at `http://localhost:3000` with seeded demo data and working login (`sarah@example.com` / `password123`).
2. All PoC routes render without errors; data persists to Postgres across restarts.
3. `git push` to Railway-linked repo produces a live URL where the seeded demo data is usable end-to-end (invite → accept → booking visible on both sides).
4. `bundle exec rspec` passes with the minimum coverage above.
5. Theme toggle survives a page reload (cookie-backed).
