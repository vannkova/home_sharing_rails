# Home Sharing Rails Rewrite — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Port the React/TypeScript PoC at `../home_sharing_platform/` to a Rails 7.2 + Hotwire + Tailwind monolith backed by Postgres, deployed to Railway via Docker, with the PoC's demo data seeded.

**Architecture:** Rails monolith with namespaced controllers (`Public::*`, `Homeowner::*`, `Guest::*`). Devise without email modules (no SMTP). Invitation is a first-class model — link-based delivery via clipboard. Leaflet map + custom calendar via Stimulus. Two themes (`modern`/`luxury`) toggled via `data-theme` cookie.

**Tech Stack:** Ruby 3.3, Rails 7.2, Postgres 16, Devise, jsbundling-rails (esbuild), tailwindcss-rails, Hotwire (Turbo + Stimulus), Leaflet 1.9, RSpec + FactoryBot, Docker, Railway.

**Reference spec:** `docs/superpowers/specs/2026-04-14-rails-rewrite-design.md`
**Reference PoC:** `../home_sharing_platform/src/` (especially `data/*.ts` for seed data)

**Conventions:**

- Work from the repo root `/home/vanka/PoC/railway_test/home_sharing_rails/`.
- Every task ends with a commit. Message format: `<type>: <summary>` (e.g., `feat: add Booking model`).
- Run tests via `bundle exec rspec [path]`. Run the app via `bin/dev`.
- When TDD steps say "verify test fails", the failure must be the one the test anticipates (missing method, wrong value) — not an unrelated error (syntax, load error). If it's unrelated, fix it before proceeding.

---

## Phase 0 — Scaffold

### Task 1: Create Rails app

**Files:** Creates the project tree.

- [ ] **Step 1: Run the Rails installer**

```bash
cd /home/vanka/PoC/railway_test
# Use existing folder by running `rails new .` inside it — repo is already git-initialised with the spec.
cd home_sharing_rails
# Install rails into a local bundle if not present
gem install rails -v '7.2.2' --no-document
rails new . --database=postgresql --javascript=esbuild --css=tailwind --skip-action-mailer --skip-action-mailbox --skip-action-cable --skip-active-storage --skip-jbuilder --skip-test --skip-keeps --force
```

`--force` lets Rails write into the existing folder alongside the spec.

- [ ] **Step 2: Pin Ruby version**

Edit `.ruby-version` (Rails creates it) so it reads `3.3.0` (or your installed patch of 3.3). Edit `Gemfile` top line:

```ruby
ruby "~> 3.3"
```

- [ ] **Step 3: Verify the app boots**

```bash
bin/rails -v
# Expected: Rails 7.2.x
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "chore: scaffold Rails 7.2 app (postgres, esbuild, tailwind)"
```

---

### Task 2: Add gems and JS deps

**Files:**
- Modify: `Gemfile`
- Modify: `package.json`

- [ ] **Step 1: Add gems to Gemfile**

Append outside any group:

```ruby
gem "devise", "~> 4.9"
```

Inside the `:development, :test` group:

```ruby
gem "rspec-rails", "~> 7.0"
gem "factory_bot_rails", "~> 6.4"
gem "database_cleaner-active_record", "~> 2.2"
```

- [ ] **Step 2: Install gems**

```bash
bundle install
```

- [ ] **Step 3: Add Leaflet to JS deps**

```bash
bin/importmap pin leaflet 2>/dev/null || true   # noop — we use esbuild
yarn add leaflet @types/leaflet 2>/dev/null || npm install leaflet
```

Confirm `leaflet` is in `package.json` dependencies.

- [ ] **Step 4: Commit**

```bash
git add Gemfile Gemfile.lock package.json package-lock.json yarn.lock 2>/dev/null
git commit -m "chore: add devise, rspec, factory_bot, leaflet"
```

---

### Task 3: Install RSpec + FactoryBot

**Files:**
- Create: `spec/rails_helper.rb` (generator output)
- Create: `spec/support/factory_bot.rb`
- Create: `spec/support/database_cleaner.rb`
- Modify: `spec/rails_helper.rb`

- [ ] **Step 1: Run RSpec installer**

```bash
bin/rails generate rspec:install
```

- [ ] **Step 2: Create support files**

Create `spec/support/factory_bot.rb`:

```ruby
RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
end
```

Create `spec/support/database_cleaner.rb`:

```ruby
RSpec.configure do |config|
  config.before(:suite) do
    DatabaseCleaner.strategy = :truncation
    DatabaseCleaner.clean_with(:truncation)
  end

  config.around(:each) do |example|
    DatabaseCleaner.cleaning { example.run }
  end
end
```

- [ ] **Step 3: Load support files**

Uncomment `Dir[Rails.root.join('spec', 'support', '**', '*.rb')].sort.each { |f| require f }` in `spec/rails_helper.rb` and disable transactional fixtures:

```ruby
config.use_transactional_fixtures = false
```

- [ ] **Step 4: Verify RSpec runs**

```bash
bundle exec rspec
# Expected: "No examples found." and exit code 0.
```

- [ ] **Step 5: Commit**

```bash
git add spec/ .rspec
git commit -m "chore: install RSpec + FactoryBot + DatabaseCleaner"
```

---

### Task 4: Create dev and test databases

**Files:**
- Modify: `config/database.yml` (only if needed)

- [ ] **Step 1: Start Postgres**

Ensure Postgres is running locally (`pg_isready` should return `accepting connections`). If you don't have Postgres locally yet, the Docker compose in Task 42 covers this; for now install via OS package manager or run `docker run -d --name pg -e POSTGRES_PASSWORD=postgres -p 5432:5432 postgres:16`.

- [ ] **Step 2: Override DB URL for the local connection**

If the default `database.yml` user isn't `postgres`, export for this shell:

```bash
export DATABASE_URL=postgres://postgres:postgres@localhost:5432/home_sharing_development
```

- [ ] **Step 3: Create DBs**

```bash
bin/rails db:create
# Expected: "Created database 'home_sharing_development'" and test DB.
```

- [ ] **Step 4: Commit (no file changes expected)**

If `config/database.yml` was edited, commit it:

```bash
git add config/database.yml 2>/dev/null
git diff --staged --quiet || git commit -m "chore: configure local postgres"
```

---

## Phase 1 — User and Devise

### Task 5: Install Devise

**Files:**
- Create: `config/initializers/devise.rb`
- Modify: `config/environments/development.rb`, `config/routes.rb`

- [ ] **Step 1: Run installer**

```bash
bin/rails generate devise:install
```

- [ ] **Step 2: Configure host and flash**

In `config/environments/development.rb`, above the final `end`:

```ruby
config.action_mailer.default_url_options = { host: "localhost", port: 3000 }
```

In `app/views/layouts/application.html.erb`, inside `<body>`, above `<%= yield %>`:

```erb
<p class="notice"><%= notice %></p>
<p class="alert"><%= alert %></p>
```

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "chore: install devise"
```

---

### Task 6: Generate User with role flags

**Files:**
- Create: `db/migrate/*_devise_create_users.rb`
- Create: `app/models/user.rb`
- Modify: `config/initializers/devise.rb` (strip email modules)

- [ ] **Step 1: Generate Devise user**

```bash
bin/rails generate devise User name:string homeowner:boolean guest:boolean avatar:string
```

- [ ] **Step 2: Edit the migration**

Open `db/migrate/*_devise_create_users.rb`. In the `create_table` block, set defaults and drop commented modules:

```ruby
t.string :name, null: false
t.boolean :homeowner, null: false, default: false
t.boolean :guest, null: false, default: false
t.string :avatar
```

Remove the commented-out `:confirmable`, `:recoverable`, `:lockable`, and `:trackable` column blocks — not used.

- [ ] **Step 3: Trim User model**

`app/models/user.rb`:

```ruby
class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :rememberable, :validatable

  has_many :owned_properties, class_name: "Property", foreign_key: :owner_id, dependent: :destroy
  has_many :bookings_as_guest, class_name: "Booking", foreign_key: :guest_id, dependent: :destroy
  has_many :issued_invitations, class_name: "Invitation", foreign_key: :inviter_id, dependent: :destroy

  validates :name, presence: true
  validate :must_have_at_least_one_role

  before_validation :derive_avatar, on: :create

  private

  def must_have_at_least_one_role
    return if homeowner? || guest?
    errors.add(:base, "Select at least one role (host, guest, or both)")
  end

  def derive_avatar
    return if avatar.present? || name.blank?
    self.avatar = name.split.first(2).map { |p| p[0] }.join.upcase
  end
end
```

- [ ] **Step 4: Migrate**

```bash
bin/rails db:migrate
```

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: User model with homeowner/guest role flags"
```

---

### Task 7: User model specs (TDD)

**Files:**
- Create: `spec/factories/users.rb`
- Create: `spec/models/user_spec.rb`

- [ ] **Step 1: Write the factory**

`spec/factories/users.rb`:

```ruby
FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    name { "Jane Doe" }
    guest { true }
    homeowner { false }
  end
end
```

- [ ] **Step 2: Write failing specs**

`spec/models/user_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe User do
  it "requires at least one role" do
    u = build(:user, homeowner: false, guest: false)
    expect(u).not_to be_valid
    expect(u.errors[:base]).to include(/at least one role/i)
  end

  it "accepts both roles at once" do
    u = build(:user, homeowner: true, guest: true)
    expect(u).to be_valid
  end

  it "derives avatar initials from name" do
    u = create(:user, name: "Sarah Mitchell", guest: true)
    expect(u.avatar).to eq("SM")
  end
end
```

- [ ] **Step 3: Run and confirm pass**

```bash
bundle exec rspec spec/models/user_spec.rb -fd
# Expected: 3 examples, 0 failures
```

- [ ] **Step 4: Commit**

```bash
git add spec/
git commit -m "test: User role and avatar specs"
```

---

### Task 8: Custom RegistrationsController

**Files:**
- Create: `app/controllers/registrations_controller.rb`
- Modify: `config/routes.rb`

- [ ] **Step 1: Write the controller**

`app/controllers/registrations_controller.rb`:

```ruby
class RegistrationsController < Devise::RegistrationsController
  protected

  def sign_up_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :homeowner, :guest)
  end

  def account_update_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :current_password, :homeowner, :guest)
  end

  def after_sign_up_path_for(resource)
    if (token = session.delete(:invitation_token))
      invitation_path(token: token)
    else
      resource.homeowner? ? homeowner_root_path : guest_root_path
    end
  end
end
```

- [ ] **Step 2: Wire routes**

`config/routes.rb`:

```ruby
Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "registrations" }
end
```

(Leave the other routes for later tasks; `homeowner_root_path`/`guest_root_path` are defined when those namespaces are added — this controller will not be exercised until then.)

- [ ] **Step 3: Commit**

```bash
git add app/controllers/registrations_controller.rb config/routes.rb
git commit -m "feat: custom RegistrationsController supporting role flags + invitation token"
```

---

## Phase 2 — Domain models

### Task 9: Property model + ServiceContact

**Files:**
- Create: migrations, `app/models/property.rb`, `app/models/service_contact.rb`

- [ ] **Step 1: Generate models**

```bash
bin/rails generate model Property owner:references name:string location:string property_type:string description:text beds:integer baths:integer max_guests:integer image_url:string lat:decimal baths:integer access_info:text wifi_password:string emergency_contact:string
bin/rails generate model ServiceContact property:references role:string name:string phone:string
```

- [ ] **Step 2: Edit Property migration**

Replace the generated columns with:

```ruby
t.references :owner, null: false, foreign_key: { to_table: :users }
t.string  :name, null: false
t.string  :location, null: false
t.string  :property_type, null: false
t.text    :description
t.integer :beds,       null: false, default: 1
t.integer :baths,      null: false, default: 1
t.integer :max_guests, null: false, default: 2
t.string  :image_url
t.decimal :lat, precision: 10, scale: 6
t.decimal :lng, precision: 10, scale: 6
t.text    :access_info
t.string  :wifi_password
t.string  :emergency_contact
t.text    :amenities,              array: true, default: []
t.text    :house_rules,            array: true, default: []
t.text    :departure_instructions, array: true, default: []
t.timestamps
```

- [ ] **Step 3: Edit Property model**

`app/models/property.rb`:

```ruby
class Property < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :service_contacts, dependent: :destroy
  has_many :bookings, dependent: :destroy
  has_many :invitations, dependent: :destroy
  accepts_nested_attributes_for :service_contacts, allow_destroy: true

  validates :name, :location, :property_type, presence: true
  validates :beds, :baths, :max_guests, numericality: { greater_than: 0 }

  def guest_count
    bookings.where(status: %i[confirmed pending]).sum(:guests)
  end

  def upcoming_stays
    bookings.where(status: :confirmed).where("check_in >= ?", Date.current).count
  end
end
```

- [ ] **Step 4: Edit ServiceContact model**

`app/models/service_contact.rb`:

```ruby
class ServiceContact < ApplicationRecord
  belongs_to :property
  validates :role, :name, :phone, presence: true
end
```

- [ ] **Step 5: Migrate**

```bash
bin/rails db:migrate
```

- [ ] **Step 6: Factories**

`spec/factories/properties.rb`:

```ruby
FactoryBot.define do
  factory :property do
    association :owner, factory: [:user, :homeowner]
    name { "Mountain Cabin" }
    location { "Aspen, Colorado" }
    property_type { "Cabin" }
    description { "Cosy retreat" }
    beds { 3 }
    baths { 2 }
    max_guests { 6 }
    image_url { "https://example.com/img.jpg" }
    lat { 39.1911 }
    lng { -106.8175 }
    amenities { %w[WiFi Fireplace] }
    house_rules { ["No smoking"] }
    departure_instructions { ["Run dishwasher"] }
  end
end

FactoryBot.define do
  factory :service_contact do
    property
    role { "Plumber" }
    name { "Mike" }
    phone { "555-0100" }
  end
end
```

Extend `spec/factories/users.rb` with a trait:

```ruby
factory :user do
  # existing attrs
  trait :homeowner do
    homeowner { true }
    guest { false }
  end
end
```

- [ ] **Step 7: Run sanity spec**

Create `spec/models/property_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe Property do
  it "is valid with default factory" do
    expect(build(:property)).to be_valid
  end

  it "stores amenities as an array" do
    p = create(:property, amenities: %w[Pool Gym])
    expect(p.reload.amenities).to eq(%w[Pool Gym])
  end
end
```

Run: `bundle exec rspec spec/models/property_spec.rb -fd` → 2 passing.

- [ ] **Step 8: Commit**

```bash
git add -A
git commit -m "feat: Property model with Postgres arrays + ServiceContact"
```

---

### Task 10: Booking model (TDD)

**Files:**
- Create: migration, `app/models/booking.rb`, `spec/models/booking_spec.rb`, `spec/factories/bookings.rb`

- [ ] **Step 1: Generate migration**

```bash
bin/rails generate model Booking property:references guest:references check_in:date check_out:date guests:integer status:integer message:text waiver_accepted:boolean invitation:references
```

- [ ] **Step 2: Edit migration**

```ruby
t.references :property,   null: false, foreign_key: true
t.references :guest,      null: false, foreign_key: { to_table: :users }
t.date    :check_in,  null: false
t.date    :check_out, null: false
t.integer :guests,    null: false
t.integer :status,    null: false, default: 1   # pending
t.text    :message
t.boolean :waiver_accepted, null: false, default: false
t.references :invitation, foreign_key: true
t.timestamps
```

- [ ] **Step 3: Migrate**

```bash
bin/rails db:migrate
```

- [ ] **Step 4: Factory**

`spec/factories/bookings.rb`:

```ruby
FactoryBot.define do
  factory :booking do
    property
    association :guest, factory: [:user]
    check_in  { Date.current + 7 }
    check_out { Date.current + 10 }
    guests { 2 }
    status { :pending }
    waiver_accepted { true }
  end
end
```

- [ ] **Step 5: Write failing specs**

`spec/models/booking_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe Booking do
  it "requires check_out after check_in" do
    b = build(:booking, check_in: Date.current, check_out: Date.current)
    expect(b).not_to be_valid
    expect(b.errors[:check_out]).to be_present
  end

  it "rejects guests above property max_guests" do
    p = create(:property, max_guests: 2)
    b = build(:booking, property: p, guests: 5)
    expect(b).not_to be_valid
    expect(b.errors[:guests]).to be_present
  end

  it "rejects overlap with an existing confirmed booking" do
    p = create(:property)
    create(:booking, property: p, status: :confirmed, check_in: "2026-05-01", check_out: "2026-05-05")
    overlap = build(:booking, property: p, status: :pending, check_in: "2026-05-03", check_out: "2026-05-07")
    expect(overlap).not_to be_valid
    expect(overlap.errors[:base]).to include(/overlap/i)
  end

  it "allows overlap with a declined booking" do
    p = create(:property)
    create(:booking, property: p, status: :declined, check_in: "2026-05-01", check_out: "2026-05-05")
    ok = build(:booking, property: p, status: :pending, check_in: "2026-05-03", check_out: "2026-05-07")
    expect(ok).to be_valid
  end
end
```

Run: `bundle exec rspec spec/models/booking_spec.rb` → all fail (no Booking model logic yet).

- [ ] **Step 6: Implement Booking model**

`app/models/booking.rb`:

```ruby
class Booking < ApplicationRecord
  enum :status, { confirmed: 0, pending: 1, declined: 2, cancelled: 3 }

  belongs_to :property
  belongs_to :guest, class_name: "User"
  belongs_to :invitation, optional: true

  validates :check_in, :check_out, :guests, presence: true
  validate :check_out_after_check_in
  validate :respects_max_guests
  validate :no_overlap_with_confirmed

  private

  def check_out_after_check_in
    return if check_in.blank? || check_out.blank?
    errors.add(:check_out, "must be after check-in") if check_out <= check_in
  end

  def respects_max_guests
    return if property.blank? || guests.blank?
    errors.add(:guests, "exceeds property max (#{property.max_guests})") if guests > property.max_guests
  end

  def no_overlap_with_confirmed
    return if property.blank? || check_in.blank? || check_out.blank?
    scope = property.bookings.where(status: :confirmed).where.not(id: id)
    overlapping = scope.where("check_in < ? AND check_out > ?", check_out, check_in).exists?
    errors.add(:base, "Dates overlap with an existing confirmed booking") if overlapping
  end
end
```

- [ ] **Step 7: Run specs**

```bash
bundle exec rspec spec/models/booking_spec.rb -fd
# Expected: 4 examples, 0 failures
```

- [ ] **Step 8: Commit**

```bash
git add -A
git commit -m "feat: Booking model with overlap/capacity validations"
```

---

### Task 11: Invitation model (TDD)

**Files:**
- Create: migration, `app/models/invitation.rb`, `spec/models/invitation_spec.rb`, `spec/factories/invitations.rb`

- [ ] **Step 1: Generate migration**

```bash
bin/rails generate model Invitation token:string:uniq property:references inviter:references guest_email:string guest_name:string message:text from_date:date to_date:date status:integer accepted_booking_id:bigint
```

- [ ] **Step 2: Edit migration**

```ruby
t.string  :token, null: false
t.references :property, null: false, foreign_key: true
t.references :inviter,  null: false, foreign_key: { to_table: :users }
t.string  :guest_email, null: false
t.string  :guest_name
t.text    :message
t.date    :from_date, null: false
t.date    :to_date,   null: false
t.integer :status, null: false, default: 0   # pending
t.bigint  :accepted_booking_id
t.timestamps
# index on token is auto-created by the :uniq generator hint; confirm it exists
```

- [ ] **Step 3: Migrate**

```bash
bin/rails db:migrate
```

- [ ] **Step 4: Factory**

`spec/factories/invitations.rb`:

```ruby
FactoryBot.define do
  factory :invitation do
    property
    association :inviter, factory: [:user, :homeowner]
    guest_email { "guest@example.com" }
    guest_name  { "Guest" }
    message     { "Come stay!" }
    from_date   { Date.current + 30 }
    to_date     { Date.current + 35 }
    status      { :pending }
  end
end
```

- [ ] **Step 5: Failing specs**

`spec/models/invitation_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe Invitation do
  it "auto-generates a URL-safe token" do
    inv = create(:invitation)
    expect(inv.token).to match(/\A[\w\-]{16,}\z/)
  end

  it "enforces token uniqueness" do
    inv1 = create(:invitation)
    inv2 = build(:invitation, token: inv1.token)
    expect(inv2).not_to be_valid
  end

  it "to_param returns the token" do
    inv = create(:invitation)
    expect(inv.to_param).to eq(inv.token)
  end
end
```

Run: `bundle exec rspec spec/models/invitation_spec.rb` → failures.

- [ ] **Step 6: Implement**

`app/models/invitation.rb`:

```ruby
class Invitation < ApplicationRecord
  enum :status, { pending: 0, accepted: 1, revoked: 2 }

  belongs_to :property
  belongs_to :inviter, class_name: "User"
  belongs_to :accepted_booking, class_name: "Booking", optional: true, foreign_key: :accepted_booking_id

  validates :guest_email, :from_date, :to_date, presence: true
  validates :token, presence: true, uniqueness: true
  validate  :to_after_from

  before_validation :ensure_token, on: :create

  def to_param = token

  private

  def ensure_token
    self.token ||= SecureRandom.urlsafe_base64(16)
  end

  def to_after_from
    return if from_date.blank? || to_date.blank?
    errors.add(:to_date, "must be after from-date") if to_date <= from_date
  end
end
```

- [ ] **Step 7: Pass**

```bash
bundle exec rspec spec/models/invitation_spec.rb -fd
# Expected: 3 examples, 0 failures
```

- [ ] **Step 8: Commit**

```bash
git add -A
git commit -m "feat: Invitation model with token generation"
```

---

## Phase 3 — Theming and layouts

### Task 12: Tailwind + theme CSS variables

**Files:**
- Modify: `app/assets/stylesheets/application.tailwind.css`
- Modify: `tailwind.config.js` (auto-generated if not present by `tailwindcss-rails` — check)

- [ ] **Step 1: Ensure Tailwind config exists**

If `tailwind.config.js` is missing, create it (otherwise edit existing):

```js
module.exports = {
  content: ["./app/views/**/*.{erb,html}", "./app/helpers/**/*.rb", "./app/javascript/**/*.js"],
  theme: { extend: {} },
  plugins: [],
}
```

- [ ] **Step 2: Replace stylesheet content**

`app/assets/stylesheets/application.tailwind.css`:

```css
@tailwind base;
@tailwind components;
@tailwind utilities;

:root[data-theme="modern"] {
  --bg: #f8fafc;
  --surface: #ffffff;
  --fg: #0f172a;
  --muted: #64748b;
  --accent: #2563eb;
  --accent-fg: #ffffff;
  --border: #e2e8f0;
}

:root[data-theme="luxury"] {
  --bg: #0b0b0d;
  --surface: #141418;
  --fg: #f5ecd7;
  --muted: #9a8f74;
  --accent: #c9a24b;
  --accent-fg: #1a1410;
  --border: #2a2620;
}

@layer base {
  html, body { background: var(--bg); color: var(--fg); }
  a { color: var(--accent); }
}
```

- [ ] **Step 3: Build CSS once**

```bash
bin/rails tailwindcss:build
# Expected: writes app/assets/builds/tailwind.css without errors.
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "style: Tailwind with modern/luxury CSS variables"
```

---

### Task 13: Theme Stimulus controller + cookie helper

**Files:**
- Create: `app/javascript/controllers/theme_controller.js`
- Create: `app/helpers/theme_helper.rb`
- Modify: `app/javascript/controllers/index.js`

- [ ] **Step 1: Helper**

`app/helpers/theme_helper.rb`:

```ruby
module ThemeHelper
  THEMES = %w[modern luxury].freeze

  def current_theme
    t = cookies[:theme]
    THEMES.include?(t) ? t : "modern"
  end
end
```

- [ ] **Step 2: Stimulus controller**

`app/javascript/controllers/theme_controller.js`:

```js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggle() {
    const html = document.documentElement
    const next = html.dataset.theme === "luxury" ? "modern" : "luxury"
    html.dataset.theme = next
    document.cookie = `theme=${next}; path=/; max-age=31536000; SameSite=Lax`
  }
}
```

- [ ] **Step 3: Register**

Ensure `app/javascript/controllers/index.js` has `eagerLoadControllersFrom("controllers", application)` or a manual registration for `theme`. If generated via `bin/rails stimulus:manifest:update`, re-run it:

```bash
bin/rails stimulus:manifest:update
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: theme toggle via Stimulus + cookie"
```

---

### Task 14: Application + dashboard layouts

**Files:**
- Modify: `app/views/layouts/application.html.erb`
- Create: `app/views/layouts/dashboard.html.erb`
- Create: `app/views/shared/_header.html.erb`, `_footer.html.erb`, `_sidebar.html.erb`, `_topbar.html.erb`

- [ ] **Step 1: Application layout**

`app/views/layouts/application.html.erb`:

```erb
<!DOCTYPE html>
<html data-theme="<%= current_theme %>">
  <head>
    <title>Home Sharing</title>
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    <%= stylesheet_link_tag "tailwind", "inter-font", "data-turbo-track": "reload" %>
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_include_tag "application", defer: true %>
  </head>
  <body class="min-h-screen">
    <%= render "shared/header" %>
    <main class="mx-auto max-w-6xl p-6">
      <% if notice %><p class="mb-4 rounded bg-green-100 p-3 text-green-800"><%= notice %></p><% end %>
      <% if alert %><p class="mb-4 rounded bg-red-100 p-3 text-red-800"><%= alert %></p><% end %>
      <%= yield %>
    </main>
    <%= render "shared/footer" %>
  </body>
</html>
```

Remove the `inter-font` stylesheet_link_tag if you don't plan to add it; plain Tailwind is fine.

- [ ] **Step 2: Header partial**

`app/views/shared/_header.html.erb`:

```erb
<header class="flex items-center justify-between border-b p-4" style="border-color: var(--border)">
  <%= link_to "Home Sharing", root_path, class: "text-xl font-semibold" %>
  <nav class="flex items-center gap-4 text-sm">
    <%= link_to "How it works", how_it_works_path %>
    <%= link_to "Pricing", pricing_path %>
    <%= link_to "About", about_path %>
    <button data-controller="theme" data-action="click->theme#toggle"
            class="rounded border px-3 py-1" style="border-color: var(--border)">
      Theme
    </button>
    <% if user_signed_in? %>
      <%= link_to "Dashboard", current_user.homeowner? ? homeowner_root_path : guest_root_path %>
      <%= button_to "Sign out", destroy_user_session_path, method: :delete, class: "rounded border px-3 py-1", style: "border-color: var(--border)" %>
    <% else %>
      <%= link_to "Sign in", new_user_session_path %>
      <%= link_to "Sign up", new_user_registration_path, class: "rounded bg-[color:var(--accent)] px-3 py-1 text-[color:var(--accent-fg)]" %>
    <% end %>
  </nav>
</header>
```

- [ ] **Step 3: Footer partial**

`app/views/shared/_footer.html.erb`:

```erb
<footer class="mt-12 border-t p-6 text-center text-sm" style="border-color: var(--border); color: var(--muted)">
  <%= link_to "Concierge", concierge_path, class: "mx-2" %>
  <%= link_to "Cancellation policy", cancellation_policy_path, class: "mx-2" %>
  <p class="mt-2">© <%= Date.current.year %> Home Sharing</p>
</footer>
```

- [ ] **Step 4: Dashboard layout**

`app/views/layouts/dashboard.html.erb`:

```erb
<!DOCTYPE html>
<html data-theme="<%= current_theme %>">
  <head>
    <title>Dashboard · Home Sharing</title>
    <%= csrf_meta_tags %>
    <%= stylesheet_link_tag "tailwind", "data-turbo-track": "reload" %>
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_include_tag "application", defer: true %>
  </head>
  <body class="min-h-screen">
    <div class="flex">
      <%= render "shared/sidebar" %>
      <div class="flex-1">
        <%= render "shared/topbar" %>
        <main class="p-6">
          <% if notice %><p class="mb-4 rounded bg-green-100 p-3 text-green-800"><%= notice %></p><% end %>
          <% if alert %><p class="mb-4 rounded bg-red-100 p-3 text-red-800"><%= alert %></p><% end %>
          <%= yield %>
        </main>
      </div>
    </div>
  </body>
</html>
```

- [ ] **Step 5: Sidebar and topbar partials**

`app/views/shared/_sidebar.html.erb`:

```erb
<aside class="min-h-screen w-56 border-r p-4" style="border-color: var(--border)">
  <%= link_to "Home Sharing", root_path, class: "block text-lg font-semibold mb-6" %>
  <% if current_user&.homeowner? && request.path.start_with?("/dashboard") %>
    <nav class="space-y-2 text-sm">
      <%= link_to "Overview",   homeowner_root_path,           class: "block" %>
      <%= link_to "Properties", homeowner_properties_path,     class: "block" %>
      <%= link_to "Bookings",   homeowner_bookings_path,       class: "block" %>
      <%= link_to "Settings",   settings_path,                 class: "block" %>
    </nav>
  <% elsif current_user&.guest? && request.path.start_with?("/guest") %>
    <nav class="space-y-2 text-sm">
      <%= link_to "Overview", guest_root_path,           class: "block" %>
      <%= link_to "Explore",  guest_explore_path,        class: "block" %>
      <%= link_to "Bookings", guest_bookings_path,       class: "block" %>
      <%= link_to "Settings", settings_path,             class: "block" %>
    </nav>
  <% end %>
</aside>
```

`app/views/shared/_topbar.html.erb`:

```erb
<div class="flex items-center justify-between border-b p-3" style="border-color: var(--border)">
  <span class="text-sm" style="color: var(--muted)">Signed in as <%= current_user&.email %></span>
  <div class="flex items-center gap-3">
    <button data-controller="theme" data-action="click->theme#toggle" class="rounded border px-3 py-1" style="border-color: var(--border)">Theme</button>
    <%= button_to "Sign out", destroy_user_session_path, method: :delete, class: "rounded border px-3 py-1", style: "border-color: var(--border)" %>
  </div>
</div>
```

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: application + dashboard layouts, header/sidebar/topbar/footer"
```

---

## Phase 4 — Public pages

### Task 15: Public::PagesController with six routes

**Files:**
- Create: `app/controllers/public/pages_controller.rb`
- Create: `app/views/public/pages/landing.html.erb` (+ 5 others)
- Modify: `config/routes.rb`

- [ ] **Step 1: Routes**

Replace the `devise_for` block context — update `config/routes.rb` to:

```ruby
Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "registrations" }

  root "public/pages#landing"
  get "/how-it-works",        to: "public/pages#how_it_works",        as: :how_it_works
  get "/pricing",             to: "public/pages#pricing",             as: :pricing
  get "/about",               to: "public/pages#about",               as: :about
  get "/concierge",           to: "public/pages#concierge",           as: :concierge
  get "/cancellation-policy", to: "public/pages#cancellation_policy", as: :cancellation_policy

  # Remainder of routes are added in later tasks.
end
```

- [ ] **Step 2: Controller**

`app/controllers/public/pages_controller.rb`:

```ruby
class Public::PagesController < ApplicationController
  def landing; end
  def how_it_works; end
  def pricing; end
  def about; end
  def concierge; end
  def cancellation_policy; end
end
```

- [ ] **Step 3: Views (mirror PoC copy at a high level — short static content)**

Create six files under `app/views/public/pages/`. For each, keep content brief (~1 screen) paraphrasing the PoC pages. Example `landing.html.erb`:

```erb
<section class="py-16 text-center">
  <h1 class="text-4xl font-semibold">Share your home. Stay at theirs.</h1>
  <p class="mt-4 text-lg" style="color: var(--muted)">A private home-sharing platform for trusted circles.</p>
  <div class="mt-8 flex justify-center gap-3">
    <%= link_to "Get started", new_user_registration_path, class: "rounded bg-[color:var(--accent)] px-4 py-2 text-[color:var(--accent-fg)]" %>
    <%= link_to "How it works", how_it_works_path, class: "rounded border px-4 py-2", style: "border-color: var(--border)" %>
  </div>
</section>
```

Minimal placeholder content for the others (`how_it_works.html.erb`, `pricing.html.erb`, `about.html.erb`, `concierge.html.erb`, `cancellation_policy.html.erb`) — copy short descriptions from `../home_sharing_platform/src/pages/public/*.tsx`. Each view must include `<h1>` and at least one paragraph so the request specs pass.

- [ ] **Step 4: Smoke spec**

`spec/requests/public_pages_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Public pages" do
  %w[/ /how-it-works /pricing /about /concierge /cancellation-policy].each do |path|
    it "GET #{path} returns 200" do
      get path
      expect(response).to have_http_status(:ok)
    end
  end
end
```

Run: `bundle exec rspec spec/requests/public_pages_spec.rb -fd` → 6 passing.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: six public marketing pages"
```

---

## Phase 5 — Homeowner namespace

### Task 16: Homeowner::BaseController + dashboard

**Files:**
- Create: `app/controllers/homeowner/base_controller.rb`
- Create: `app/controllers/homeowner/dashboard_controller.rb`
- Create: `app/views/homeowner/dashboard/index.html.erb`
- Modify: `config/routes.rb`

- [ ] **Step 1: Routes**

Add to `config/routes.rb` (before the final `end`):

```ruby
namespace :homeowner, path: "dashboard" do
  root "dashboard#index"
  resources :properties do
    resources :invitations, only: [:new, :create]
    member { delete :destroy_invitation }
  end
  resources :bookings, only: [:index] do
    member do
      patch :confirm
      patch :decline
    end
  end
  resources :invitations, only: [:update]   # revoke
end
```

- [ ] **Step 2: Base controller**

`app/controllers/homeowner/base_controller.rb`:

```ruby
class Homeowner::BaseController < ApplicationController
  layout "dashboard"
  before_action :authenticate_user!
  before_action :require_homeowner

  private

  def require_homeowner
    redirect_to root_path, alert: "Homeowner access only." unless current_user.homeowner?
  end
end
```

- [ ] **Step 3: Dashboard**

`app/controllers/homeowner/dashboard_controller.rb`:

```ruby
class Homeowner::DashboardController < Homeowner::BaseController
  def index
    @properties = current_user.owned_properties.order(:name)
    @pending_bookings = Booking.joins(:property).where(properties: { owner_id: current_user.id }, status: :pending).count
  end
end
```

`app/views/homeowner/dashboard/index.html.erb`:

```erb
<h1 class="text-2xl font-semibold">Overview</h1>
<div class="mt-6 grid grid-cols-3 gap-4">
  <div class="rounded border p-4" style="border-color: var(--border)">
    <div class="text-3xl font-semibold"><%= @properties.size %></div>
    <div style="color: var(--muted)">Properties</div>
  </div>
  <div class="rounded border p-4" style="border-color: var(--border)">
    <div class="text-3xl font-semibold"><%= @pending_bookings %></div>
    <div style="color: var(--muted)">Pending bookings</div>
  </div>
</div>
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: homeowner base controller + dashboard overview"
```

---

### Task 17: Homeowner properties CRUD

**Files:**
- Create: `app/controllers/homeowner/properties_controller.rb`
- Create: views for `index`, `show`, `new`, `edit`, `_form.html.erb`

- [ ] **Step 1: Controller**

`app/controllers/homeowner/properties_controller.rb`:

```ruby
class Homeowner::PropertiesController < Homeowner::BaseController
  before_action :set_property, only: [:show, :edit, :update, :destroy]

  def index
    @properties = current_user.owned_properties.order(:name)
  end

  def show; end

  def new
    @property = current_user.owned_properties.build
    @property.service_contacts.build
  end

  def create
    @property = current_user.owned_properties.build(property_params)
    if @property.save
      redirect_to homeowner_property_path(@property), notice: "Property created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @property.update(property_params)
      redirect_to homeowner_property_path(@property), notice: "Property updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @property.destroy
    redirect_to homeowner_properties_path, notice: "Property deleted."
  end

  private

  def set_property
    @property = current_user.owned_properties.find(params[:id])
  end

  def property_params
    params.require(:property).permit(
      :name, :location, :property_type, :description, :beds, :baths, :max_guests,
      :image_url, :lat, :lng, :access_info, :wifi_password, :emergency_contact,
      amenities: [], house_rules: [], departure_instructions: [],
      service_contacts_attributes: [:id, :role, :name, :phone, :_destroy]
    )
  end
end
```

- [ ] **Step 2: Views — index**

`app/views/homeowner/properties/index.html.erb`:

```erb
<div class="flex items-center justify-between">
  <h1 class="text-2xl font-semibold">Properties</h1>
  <%= link_to "New property", new_homeowner_property_path, class: "rounded bg-[color:var(--accent)] px-3 py-2 text-[color:var(--accent-fg)]" %>
</div>

<div class="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-3">
  <% @properties.each do |p| %>
    <%= link_to homeowner_property_path(p), class: "block rounded border overflow-hidden", style: "border-color: var(--border)" do %>
      <% if p.image_url.present? %><img src="<%= p.image_url %>" class="h-40 w-full object-cover"><% end %>
      <div class="p-4">
        <div class="font-semibold"><%= p.name %></div>
        <div style="color: var(--muted)"><%= p.location %></div>
        <div class="mt-2 text-xs">Guests hosted: <%= p.guest_count %> · Upcoming: <%= p.upcoming_stays %></div>
      </div>
    <% end %>
  <% end %>
</div>
```

- [ ] **Step 3: Views — show**

`app/views/homeowner/properties/show.html.erb`:

```erb
<div class="flex items-center justify-between">
  <h1 class="text-2xl font-semibold"><%= @property.name %></h1>
  <div class="flex gap-2">
    <%= link_to "Invite a guest", new_homeowner_property_invitation_path(@property), class: "rounded bg-[color:var(--accent)] px-3 py-2 text-[color:var(--accent-fg)]" %>
    <%= link_to "Edit", edit_homeowner_property_path(@property), class: "rounded border px-3 py-2", style: "border-color: var(--border)" %>
    <%= button_to "Delete", homeowner_property_path(@property), method: :delete, data: { turbo_confirm: "Delete this property?" }, class: "rounded border px-3 py-2", style: "border-color: var(--border)" %>
  </div>
</div>
<% if @property.image_url.present? %><img src="<%= @property.image_url %>" class="mt-4 h-72 w-full object-cover rounded"><% end %>
<p class="mt-4"><%= @property.description %></p>

<div class="mt-6 grid grid-cols-2 gap-6">
  <section>
    <h2 class="font-semibold">Amenities</h2>
    <ul class="mt-2 text-sm" style="color: var(--muted)">
      <% @property.amenities.each do |a| %><li>• <%= a %></li><% end %>
    </ul>
  </section>
  <section>
    <h2 class="font-semibold">House rules</h2>
    <ul class="mt-2 text-sm" style="color: var(--muted)">
      <% @property.house_rules.each do |r| %><li>• <%= r %></li><% end %>
    </ul>
  </section>
  <section>
    <h2 class="font-semibold">Access info</h2>
    <p class="mt-2 text-sm"><%= @property.access_info %></p>
    <p class="text-sm">WiFi: <%= @property.wifi_password %></p>
    <p class="text-sm">Emergency: <%= @property.emergency_contact %></p>
  </section>
  <section>
    <h2 class="font-semibold">Service contacts</h2>
    <ul class="mt-2 text-sm">
      <% @property.service_contacts.each do |sc| %>
        <li><strong><%= sc.role %>:</strong> <%= sc.name %> — <%= sc.phone %></li>
      <% end %>
    </ul>
  </section>
</div>
```

- [ ] **Step 4: Views — form + new + edit**

`app/views/homeowner/properties/_form.html.erb`:

```erb
<%= form_with model: [:homeowner, property], class: "space-y-4 max-w-2xl" do |f| %>
  <% if property.errors.any? %>
    <div class="rounded bg-red-100 p-3 text-red-800">
      <ul><% property.errors.full_messages.each do |m| %><li><%= m %></li><% end %></ul>
    </div>
  <% end %>

  <div><%= f.label :name %><%= f.text_field :name, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :location %><%= f.text_field :location, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :property_type, "Type" %><%= f.text_field :property_type, class: "mt-1 w-full rounded border p-2" %></div>
  <div class="grid grid-cols-3 gap-4">
    <div><%= f.label :beds %><%= f.number_field :beds, class: "mt-1 w-full rounded border p-2" %></div>
    <div><%= f.label :baths %><%= f.number_field :baths, class: "mt-1 w-full rounded border p-2" %></div>
    <div><%= f.label :max_guests, "Max guests" %><%= f.number_field :max_guests, class: "mt-1 w-full rounded border p-2" %></div>
  </div>
  <div><%= f.label :image_url, "Image URL" %><%= f.url_field :image_url, class: "mt-1 w-full rounded border p-2" %></div>
  <div class="grid grid-cols-2 gap-4">
    <div><%= f.label :lat %><%= f.number_field :lat, step: "any", class: "mt-1 w-full rounded border p-2" %></div>
    <div><%= f.label :lng %><%= f.number_field :lng, step: "any", class: "mt-1 w-full rounded border p-2" %></div>
  </div>
  <div><%= f.label :description %><%= f.text_area :description, rows: 4, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :amenities, "Amenities (comma-separated)" %>
    <%= f.text_field :amenities, value: property.amenities.join(", "),
        name: "property[amenities_string]", class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :house_rules, "House rules (comma-separated)" %>
    <%= f.text_field :house_rules, value: property.house_rules.join(", "),
        name: "property[house_rules_string]", class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :departure_instructions, "Departure instructions (comma-separated)" %>
    <%= f.text_field :departure_instructions, value: property.departure_instructions.join(", "),
        name: "property[departure_instructions_string]", class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :access_info %><%= f.text_area :access_info, rows: 2, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :wifi_password %><%= f.text_field :wifi_password, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :emergency_contact %><%= f.text_field :emergency_contact, class: "mt-1 w-full rounded border p-2" %></div>

  <%= f.submit class: "rounded bg-[color:var(--accent)] px-4 py-2 text-[color:var(--accent-fg)]" %>
<% end %>
```

Note: the form uses `amenities_string`/etc. scalars. Update `property_params` in the controller:

```ruby
def property_params
  raw = params.require(:property).permit(
    :name, :location, :property_type, :description, :beds, :baths, :max_guests,
    :image_url, :lat, :lng, :access_info, :wifi_password, :emergency_contact,
    :amenities_string, :house_rules_string, :departure_instructions_string
  )
  %i[amenities house_rules departure_instructions].each do |key|
    raw[key] = raw.delete("#{key}_string").to_s.split(",").map(&:strip).reject(&:blank?)
  end
  raw
end
```

`app/views/homeowner/properties/new.html.erb`:

```erb
<h1 class="text-2xl font-semibold">New property</h1>
<div class="mt-4"><%= render "form", property: @property %></div>
```

`app/views/homeowner/properties/edit.html.erb`:

```erb
<h1 class="text-2xl font-semibold">Edit <%= @property.name %></h1>
<div class="mt-4"><%= render "form", property: @property %></div>
```

- [ ] **Step 5: Request spec for create**

`spec/requests/homeowner_properties_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Homeowner properties" do
  let(:user) { create(:user, :homeowner) }
  before { sign_in user }

  it "creates a property with arrays from comma-separated strings" do
    post homeowner_properties_path, params: {
      property: {
        name: "Lake Place", location: "Tahoe", property_type: "Cabin",
        beds: 2, baths: 1, max_guests: 4,
        amenities_string: "WiFi, Fireplace", house_rules_string: "No pets",
        departure_instructions_string: "Lock up"
      }
    }
    expect(response).to redirect_to(homeowner_property_path(Property.last))
    expect(Property.last.amenities).to eq(%w[WiFi Fireplace])
  end
end
```

Add `require "devise"` helper in `spec/rails_helper.rb`:

```ruby
config.include Devise::Test::IntegrationHelpers, type: :request
```

Run: `bundle exec rspec spec/requests/homeowner_properties_spec.rb` → 1 passing.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: homeowner properties CRUD with array-field form"
```

---

### Task 18: Homeowner invitations (create + copy-link UI)

**Files:**
- Create: `app/controllers/homeowner/invitations_controller.rb`
- Create: `app/views/homeowner/invitations/new.html.erb`, `create.html.erb`
- Create: `app/javascript/controllers/clipboard_controller.js`

- [ ] **Step 1: Controller**

`app/controllers/homeowner/invitations_controller.rb`:

```ruby
class Homeowner::InvitationsController < Homeowner::BaseController
  before_action :set_property, only: [:new, :create]

  def new
    @invitation = @property.invitations.build(
      from_date: Date.current + 14, to_date: Date.current + 17
    )
  end

  def create
    @invitation = @property.invitations.build(invitation_params.merge(inviter: current_user))
    if @invitation.save
      render :create
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    invitation = current_user.issued_invitations.find(params[:id])
    invitation.revoked! if invitation.pending?
    redirect_to homeowner_property_path(invitation.property), notice: "Invitation revoked."
  end

  private

  def set_property
    @property = current_user.owned_properties.find(params[:property_id])
  end

  def invitation_params
    params.require(:invitation).permit(:guest_email, :guest_name, :message, :from_date, :to_date)
  end
end
```

- [ ] **Step 2: new.html.erb**

```erb
<h1 class="text-2xl font-semibold">Invite to <%= @property.name %></h1>

<%= form_with model: @invitation, url: homeowner_property_invitations_path(@property), class: "mt-4 max-w-xl space-y-4" do |f| %>
  <% if @invitation.errors.any? %>
    <div class="rounded bg-red-100 p-3 text-red-800"><%= @invitation.errors.full_messages.to_sentence %></div>
  <% end %>
  <div><%= f.label :guest_email %><%= f.email_field :guest_email, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :guest_name %><%= f.text_field :guest_name, class: "mt-1 w-full rounded border p-2" %></div>
  <div class="grid grid-cols-2 gap-4">
    <div><%= f.label :from_date %><%= f.date_field :from_date, class: "mt-1 w-full rounded border p-2" %></div>
    <div><%= f.label :to_date %><%= f.date_field :to_date, class: "mt-1 w-full rounded border p-2" %></div>
  </div>
  <div><%= f.label :message %><%= f.text_area :message, rows: 3, class: "mt-1 w-full rounded border p-2" %></div>
  <%= f.submit "Create invitation", class: "rounded bg-[color:var(--accent)] px-4 py-2 text-[color:var(--accent-fg)]" %>
<% end %>
```

- [ ] **Step 3: create.html.erb (shown after successful create)**

```erb
<h1 class="text-2xl font-semibold">Invitation created</h1>
<p class="mt-2" style="color: var(--muted)">Copy the link below and send it to <%= @invitation.guest_email %> via any channel.</p>
<div class="mt-4 flex gap-2 items-center" data-controller="clipboard">
  <input type="text" readonly value="<%= invitation_url(@invitation.token) %>"
         data-clipboard-target="source"
         class="flex-1 rounded border p-2">
  <button data-action="click->clipboard#copy"
          class="rounded bg-[color:var(--accent)] px-3 py-2 text-[color:var(--accent-fg)]">Copy</button>
  <span data-clipboard-target="status" class="text-sm" style="color: var(--muted)"></span>
</div>
<p class="mt-6"><%= link_to "Back to property", homeowner_property_path(@invitation.property), class: "underline" %></p>
```

- [ ] **Step 4: Clipboard Stimulus controller**

`app/javascript/controllers/clipboard_controller.js`:

```js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "status"]

  async copy() {
    await navigator.clipboard.writeText(this.sourceTarget.value)
    this.statusTarget.textContent = "Copied!"
    setTimeout(() => this.statusTarget.textContent = "", 2000)
  }
}
```

Re-run `bin/rails stimulus:manifest:update`.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: homeowner invitation creation + copy-link UI"
```

---

### Task 19: Homeowner bookings (list + accept/decline via Turbo Frame)

**Files:**
- Create: `app/controllers/homeowner/bookings_controller.rb`
- Create: `app/views/homeowner/bookings/index.html.erb`, `_row.html.erb`, `update.turbo_stream.erb`

- [ ] **Step 1: Controller**

`app/controllers/homeowner/bookings_controller.rb`:

```ruby
class Homeowner::BookingsController < Homeowner::BaseController
  before_action :set_booking, only: [:confirm, :decline]

  def index
    @bookings = Booking.joins(:property).where(properties: { owner_id: current_user.id }).order(check_in: :asc)
  end

  def confirm
    @booking.confirmed!
    respond_with_row
  end

  def decline
    @booking.declined!
    respond_with_row
  end

  private

  def set_booking
    @booking = Booking.joins(:property).where(properties: { owner_id: current_user.id }).find(params[:id])
  end

  def respond_with_row
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace(helpers.dom_id(@booking), partial: "row", locals: { booking: @booking }) }
      format.html { redirect_to homeowner_bookings_path }
    end
  end
end
```

- [ ] **Step 2: index.html.erb**

```erb
<h1 class="text-2xl font-semibold">Bookings</h1>
<div class="mt-6 space-y-3">
  <% @bookings.each do |b| %><%= render "row", booking: b %><% end %>
  <% if @bookings.empty? %><p style="color: var(--muted)">No bookings yet.</p><% end %>
</div>
```

- [ ] **Step 3: _row.html.erb**

```erb
<div id="<%= dom_id(booking) %>" class="rounded border p-4 flex items-center justify-between" style="border-color: var(--border)">
  <div>
    <div class="font-semibold"><%= booking.property.name %></div>
    <div style="color: var(--muted)"><%= booking.guest.name %> · <%= booking.check_in %> → <%= booking.check_out %> · <%= booking.guests %> guests</div>
    <div class="text-xs uppercase tracking-wider"><%= booking.status %></div>
    <% if booking.message.present? %><p class="mt-2 text-sm"><%= booking.message %></p><% end %>
  </div>
  <% if booking.pending? %>
    <div class="flex gap-2">
      <%= button_to "Confirm", confirm_homeowner_booking_path(booking), method: :patch, class: "rounded bg-[color:var(--accent)] px-3 py-1 text-[color:var(--accent-fg)]" %>
      <%= button_to "Decline", decline_homeowner_booking_path(booking), method: :patch, class: "rounded border px-3 py-1", style: "border-color: var(--border)" %>
    </div>
  <% end %>
</div>
```

- [ ] **Step 4: Add helper**

In `app/helpers/application_helper.rb`:

```ruby
module ApplicationHelper
  def dom_id(record) = ActionView::RecordIdentifier.dom_id(record)
end
```

- [ ] **Step 5: Request spec**

`spec/requests/homeowner_bookings_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Homeowner bookings" do
  let(:owner)   { create(:user, :homeowner) }
  let(:property){ create(:property, owner: owner) }
  let(:booking) { create(:booking, property: property, status: :pending) }
  before { sign_in owner }

  it "confirms a pending booking" do
    patch confirm_homeowner_booking_path(booking)
    expect(booking.reload).to be_confirmed
  end

  it "declines a pending booking" do
    patch decline_homeowner_booking_path(booking)
    expect(booking.reload).to be_declined
  end
end
```

Run: `bundle exec rspec spec/requests/homeowner_bookings_spec.rb` → 2 passing.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: homeowner bookings list + accept/decline via Turbo Stream"
```

---

## Phase 6 — Guest namespace

### Task 20: Guest::BaseController + dashboard

**Files:**
- Create: `app/controllers/guest/base_controller.rb`
- Create: `app/controllers/guest/dashboard_controller.rb`
- Create: `app/views/guest/dashboard/index.html.erb`
- Modify: `config/routes.rb`

- [ ] **Step 1: Routes — extend `config/routes.rb`**

Append inside `Rails.application.routes.draw`:

```ruby
namespace :guest do
  root "dashboard#index"
  get "/explore", to: "explore#index"
  resources :properties, only: [:show] do
    resources :bookings, only: [:new, :create]
  end
  resources :bookings, only: [:index, :update]   # cancel
end
```

- [ ] **Step 2: Base**

`app/controllers/guest/base_controller.rb`:

```ruby
class Guest::BaseController < ApplicationController
  layout "dashboard"
  before_action :authenticate_user!
  before_action :require_guest

  private

  def require_guest
    redirect_to root_path, alert: "Guest access only." unless current_user.guest?
  end
end
```

- [ ] **Step 3: Dashboard**

`app/controllers/guest/dashboard_controller.rb`:

```ruby
class Guest::DashboardController < Guest::BaseController
  def index
    @upcoming = current_user.bookings_as_guest.where(status: :confirmed).where("check_in >= ?", Date.current).order(:check_in)
  end
end
```

`app/views/guest/dashboard/index.html.erb`:

```erb
<h1 class="text-2xl font-semibold">Your stays</h1>
<div class="mt-6 space-y-3">
  <% @upcoming.each do |b| %>
    <%= link_to guest_property_path(b.property), class: "block rounded border p-4", style: "border-color: var(--border)" do %>
      <div class="font-semibold"><%= b.property.name %></div>
      <div style="color: var(--muted)"><%= b.check_in %> → <%= b.check_out %></div>
    <% end %>
  <% end %>
  <% if @upcoming.empty? %>
    <p style="color: var(--muted)">No upcoming stays. <%= link_to "Explore properties", guest_explore_path, class: "underline" %>.</p>
  <% end %>
</div>
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: guest base controller + dashboard"
```

---

### Task 21: Guest explore map (Leaflet via Stimulus)

**Files:**
- Create: `app/controllers/guest/explore_controller.rb`
- Create: `app/views/guest/explore/index.html.erb`
- Create: `app/javascript/controllers/map_controller.js`
- Modify: `app/assets/stylesheets/application.tailwind.css` (leaflet CSS import)

- [ ] **Step 1: Controller**

`app/controllers/guest/explore_controller.rb`:

```ruby
class Guest::ExploreController < Guest::BaseController
  def index
    @properties = Property.order(:name)
    @markers = @properties.map do |p|
      { id: p.id, name: p.name, location: p.location, lat: p.lat.to_f, lng: p.lng.to_f,
        url: guest_property_path(p), image: p.image_url }
    end
  end
end
```

- [ ] **Step 2: View**

`app/views/guest/explore/index.html.erb`:

```erb
<h1 class="text-2xl font-semibold">Explore</h1>

<div id="property-map"
     data-controller="map"
     data-map-properties-value="<%= @markers.to_json %>"
     class="mt-4 h-[480px] w-full rounded border"
     style="border-color: var(--border)"></div>

<ul class="mt-6 grid grid-cols-1 gap-4 md:grid-cols-3">
  <% @properties.each do |p| %>
    <li class="rounded border overflow-hidden" style="border-color: var(--border)">
      <% if p.image_url.present? %><img src="<%= p.image_url %>" class="h-32 w-full object-cover"><% end %>
      <div class="p-3">
        <%= link_to p.name, guest_property_path(p), class: "font-semibold" %>
        <div class="text-xs" style="color: var(--muted)"><%= p.location %></div>
      </div>
    </li>
  <% end %>
</ul>
```

- [ ] **Step 3: Import Leaflet CSS**

Prepend to `app/assets/stylesheets/application.tailwind.css`:

```css
@import "leaflet/dist/leaflet.css";
```

And add Leaflet to the JS entry — in `app/javascript/application.js`:

```js
import "leaflet"
```

- [ ] **Step 4: Stimulus controller**

`app/javascript/controllers/map_controller.js`:

```js
import { Controller } from "@hotwired/stimulus"
import L from "leaflet"

export default class extends Controller {
  static values = { properties: Array }

  connect() {
    // Fix default marker icon paths so Leaflet finds them in assets pipeline.
    delete L.Icon.Default.prototype._getIconUrl
    L.Icon.Default.mergeOptions({
      iconRetinaUrl: "/leaflet/marker-icon-2x.png",
      iconUrl: "/leaflet/marker-icon.png",
      shadowUrl: "/leaflet/marker-shadow.png"
    })

    this.map = L.map(this.element).setView([39.5, -98.35], 4)
    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: "© OpenStreetMap"
    }).addTo(this.map)

    this.propertiesValue.forEach(p => {
      L.marker([p.lat, p.lng])
        .addTo(this.map)
        .bindPopup(`<strong>${p.name}</strong><br>${p.location}<br><a href="${p.url}">View</a>`)
    })
  }
}
```

Copy Leaflet's default marker icons to `public/leaflet/`:

```bash
mkdir -p public/leaflet
cp node_modules/leaflet/dist/images/marker-icon.png public/leaflet/
cp node_modules/leaflet/dist/images/marker-icon-2x.png public/leaflet/
cp node_modules/leaflet/dist/images/marker-shadow.png public/leaflet/
```

Add this copy step to a Rake task `lib/tasks/leaflet.rake` so CI/Docker builds reproduce it:

```ruby
namespace :leaflet do
  desc "Copy Leaflet marker icons into public/leaflet/"
  task :icons do
    require "fileutils"
    src = Rails.root.join("node_modules/leaflet/dist/images")
    dst = Rails.root.join("public/leaflet")
    FileUtils.mkdir_p(dst)
    FileUtils.cp(Dir.glob("#{src}/marker-*.png"), dst)
  end
end

# Hook into asset precompile
if Rake::Task.task_defined?("assets:precompile")
  Rake::Task["assets:precompile"].enhance(["leaflet:icons"])
end
```

- [ ] **Step 5: Manifest**

```bash
bin/rails stimulus:manifest:update
```

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: guest explore map with Leaflet via Stimulus"
```

---

### Task 22: Guest property detail + booking request form + calendar

**Files:**
- Create: `app/controllers/guest/properties_controller.rb`
- Create: `app/controllers/guest/bookings_controller.rb`
- Create: views `guest/properties/show.html.erb`, `guest/bookings/new.html.erb`
- Create: `app/javascript/controllers/calendar_controller.js`

- [ ] **Step 1: Controllers**

`app/controllers/guest/properties_controller.rb`:

```ruby
class Guest::PropertiesController < Guest::BaseController
  def show
    @property = Property.find(params[:id])
    @booked_ranges = @property.bookings.where(status: :confirmed)
                              .pluck(:check_in, :check_out)
                              .map { |ci, co| { from: ci.iso8601, to: co.iso8601 } }
  end
end
```

`app/controllers/guest/bookings_controller.rb`:

```ruby
class Guest::BookingsController < Guest::BaseController
  def index
    @bookings = current_user.bookings_as_guest.includes(:property).order(check_in: :desc)
  end

  def new
    property = Property.find(params[:property_id])
    @booking = property.bookings.build(guest: current_user, guests: 1)
  end

  def create
    property = Property.find(params[:property_id])
    @booking = property.bookings.build(booking_params.merge(guest: current_user, status: :pending))
    if @booking.save
      redirect_to guest_bookings_path, notice: "Request sent — awaiting host confirmation."
    else
      @property = property
      @booked_ranges = []
      render "guest/properties/show", status: :unprocessable_entity
    end
  end

  def update
    booking = current_user.bookings_as_guest.find(params[:id])
    booking.cancelled! if booking.pending? || booking.confirmed?
    redirect_to guest_bookings_path, notice: "Booking cancelled."
  end

  private

  def booking_params
    params.require(:booking).permit(:check_in, :check_out, :guests, :message, :waiver_accepted)
  end
end
```

- [ ] **Step 2: show.html.erb**

`app/views/guest/properties/show.html.erb`:

```erb
<h1 class="text-2xl font-semibold"><%= @property.name %></h1>
<p style="color: var(--muted)"><%= @property.location %></p>
<% if @property.image_url.present? %><img src="<%= @property.image_url %>" class="mt-4 h-72 w-full object-cover rounded"><% end %>
<p class="mt-4"><%= @property.description %></p>

<div class="mt-6 grid grid-cols-2 gap-6">
  <div>
    <h2 class="font-semibold">Calendar</h2>
    <div data-controller="calendar"
         data-calendar-booked-value="<%= @booked_ranges.to_json %>"
         class="mt-2"></div>
  </div>
  <div>
    <h2 class="font-semibold">Request this home</h2>
    <%= render "guest/bookings/form", property: @property, booking: (@booking || @property.bookings.build(guest: current_user, guests: 1)) %>
  </div>
</div>
```

- [ ] **Step 3: new.html.erb + _form.html.erb**

`app/views/guest/bookings/new.html.erb`:

```erb
<h1 class="text-2xl font-semibold">Book <%= Property.find(params[:property_id]).name %></h1>
<%= render "form", property: Property.find(params[:property_id]), booking: @booking %>
```

`app/views/guest/bookings/_form.html.erb`:

```erb
<%= form_with model: booking, url: guest_property_bookings_path(property), class: "mt-2 space-y-3" do |f| %>
  <% if booking.errors.any? %>
    <div class="rounded bg-red-100 p-3 text-red-800"><%= booking.errors.full_messages.to_sentence %></div>
  <% end %>
  <div class="grid grid-cols-2 gap-3">
    <div><%= f.label :check_in %><%= f.date_field :check_in, class: "mt-1 w-full rounded border p-2" %></div>
    <div><%= f.label :check_out %><%= f.date_field :check_out, class: "mt-1 w-full rounded border p-2" %></div>
  </div>
  <div><%= f.label :guests %><%= f.number_field :guests, min: 1, max: property.max_guests, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :message %><%= f.text_area :message, rows: 3, class: "mt-1 w-full rounded border p-2" %></div>
  <div class="flex items-center gap-2"><%= f.check_box :waiver_accepted %><%= f.label :waiver_accepted, "I accept the house rules and cancellation policy" %></div>
  <%= f.submit "Send request", class: "rounded bg-[color:var(--accent)] px-4 py-2 text-[color:var(--accent-fg)]" %>
<% end %>
```

- [ ] **Step 4: bookings index + cancel**

`app/views/guest/bookings/index.html.erb`:

```erb
<h1 class="text-2xl font-semibold">My bookings</h1>
<div class="mt-6 space-y-3">
  <% @bookings.each do |b| %>
    <div class="rounded border p-4 flex items-center justify-between" style="border-color: var(--border)">
      <div>
        <div class="font-semibold"><%= b.property.name %></div>
        <div style="color: var(--muted)"><%= b.check_in %> → <%= b.check_out %> · <%= b.status %></div>
      </div>
      <% unless b.cancelled? || b.declined? %>
        <%= button_to "Cancel", guest_booking_path(b), method: :patch, data: { turbo_confirm: "Cancel booking?" }, class: "rounded border px-3 py-1", style: "border-color: var(--border)" %>
      <% end %>
    </div>
  <% end %>
  <% if @bookings.empty? %><p style="color: var(--muted)">Nothing yet.</p><% end %>
</div>
```

- [ ] **Step 5: Calendar Stimulus controller**

`app/javascript/controllers/calendar_controller.js`:

```js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { booked: Array }

  connect() {
    const today = new Date()
    const year = today.getFullYear()
    const month = today.getMonth()
    const first = new Date(year, month, 1)
    const daysInMonth = new Date(year, month + 1, 0).getDate()
    const isBooked = (d) => this.bookedValue.some(r => {
      const from = new Date(r.from), to = new Date(r.to)
      return d >= from && d < to
    })

    const grid = document.createElement("div")
    grid.className = "grid grid-cols-7 gap-1 text-center text-sm"
    for (let i = 0; i < first.getDay(); i++) grid.appendChild(document.createElement("div"))
    for (let d = 1; d <= daysInMonth; d++) {
      const cell = document.createElement("div")
      const date = new Date(year, month, d)
      cell.textContent = d
      cell.className = "rounded p-1 " + (isBooked(date) ? "bg-red-200 line-through" : "")
      grid.appendChild(cell)
    }
    this.element.appendChild(grid)
  }
}
```

- [ ] **Step 6: Update manifest**

```bash
bin/rails stimulus:manifest:update
```

- [ ] **Step 7: Request spec**

`spec/requests/guest_bookings_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Guest bookings" do
  let(:guest)   { create(:user) }                         # guest trait is default
  let(:owner)   { create(:user, :homeowner) }
  let(:property){ create(:property, owner: owner, max_guests: 4) }
  before { sign_in guest }

  it "creates a pending booking" do
    post guest_property_bookings_path(property), params: {
      booking: { check_in: "2027-01-01", check_out: "2027-01-05", guests: 2, message: "Hi", waiver_accepted: true }
    }
    expect(response).to redirect_to(guest_bookings_path)
    expect(property.bookings.last).to be_pending
  end
end
```

Run: `bundle exec rspec spec/requests/guest_bookings_spec.rb`.

- [ ] **Step 8: Commit**

```bash
git add -A
git commit -m "feat: guest property detail + booking request + calendar"
```

---

## Phase 7 — Public invitation landing

### Task 23: InvitationsController#show + accept

**Files:**
- Create: `app/controllers/invitations_controller.rb`
- Create: `app/views/invitations/show.html.erb`
- Modify: `config/routes.rb`, `app/controllers/registrations_controller.rb`, `app/controllers/users/sessions_controller.rb` (new override)

- [ ] **Step 1: Routes**

Inside `config/routes.rb`:

```ruby
get  "/invitations/:token",        to: "invitations#show",   as: :invitation
post "/invitations/:token/accept", to: "invitations#accept", as: :accept_invitation
```

- [ ] **Step 2: Controller**

`app/controllers/invitations_controller.rb`:

```ruby
class InvitationsController < ApplicationController
  before_action :set_invitation

  def show
    unless user_signed_in?
      session[:invitation_token] = @invitation.token
      redirect_to new_user_registration_path and return
    end
    ensure_guest_role_for_current_user
  end

  def accept
    unless user_signed_in?
      session[:invitation_token] = @invitation.token
      redirect_to new_user_registration_path and return
    end
    ensure_guest_role_for_current_user

    check_in  = params[:check_in]  || @invitation.from_date
    check_out = params[:check_out] || @invitation.to_date
    guests    = params[:guests].presence || 1

    booking = @invitation.property.bookings.build(
      guest: current_user,
      check_in: check_in,
      check_out: check_out,
      guests: guests.to_i,
      status: :confirmed,
      message: @invitation.message,
      waiver_accepted: true,
      invitation: @invitation
    )

    if booking.save
      @invitation.update!(status: :accepted, accepted_booking_id: booking.id)
      redirect_to guest_bookings_path, notice: "Invitation accepted — stay confirmed."
    else
      redirect_to invitation_path(@invitation.token), alert: booking.errors.full_messages.to_sentence
    end
  end

  private

  def set_invitation
    @invitation = Invitation.find_by!(token: params[:token])
    redirect_to root_path, alert: "This invitation is no longer valid." unless @invitation.pending?
  end

  def ensure_guest_role_for_current_user
    return if current_user.guest?
    current_user.update!(guest: true)
  end
end
```

- [ ] **Step 3: show.html.erb**

```erb
<section class="mx-auto max-w-xl rounded border p-6" style="border-color: var(--border)">
  <h1 class="text-2xl font-semibold">You've been invited</h1>
  <p class="mt-2" style="color: var(--muted)"><%= @invitation.inviter.name %> is inviting you to stay at <strong><%= @invitation.property.name %></strong> in <%= @invitation.property.location %>.</p>
  <% if @invitation.message.present? %><blockquote class="mt-4 border-l-4 pl-4"><%= @invitation.message %></blockquote><% end %>
  <%= form_with url: accept_invitation_path(@invitation.token), method: :post, class: "mt-6 space-y-3" do %>
    <div class="grid grid-cols-2 gap-3">
      <label>Check-in <input type="date" name="check_in" value="<%= @invitation.from_date %>" class="mt-1 w-full rounded border p-2"></label>
      <label>Check-out <input type="date" name="check_out" value="<%= @invitation.to_date %>" class="mt-1 w-full rounded border p-2"></label>
    </div>
    <label class="block">Guests <input type="number" name="guests" min="1" max="<%= @invitation.property.max_guests %>" value="1" class="mt-1 w-full rounded border p-2"></label>
    <button class="rounded bg-[color:var(--accent)] px-4 py-2 text-[color:var(--accent-fg)]">Accept and book</button>
  <% end %>
</section>
```

- [ ] **Step 4: Capture invitation_token on sign-in too**

Create `app/controllers/sessions_controller.rb`:

```ruby
class SessionsController < Devise::SessionsController
  def after_sign_in_path_for(resource)
    if (token = session.delete(:invitation_token))
      invitation_path(token: token)
    else
      super
    end
  end
end
```

Wire it: in `config/routes.rb`'s `devise_for`, swap to:

```ruby
devise_for :users, controllers: { registrations: "registrations", sessions: "sessions" }
```

- [ ] **Step 5: Request spec**

`spec/requests/invitations_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Invitations" do
  let(:owner)      { create(:user, :homeowner) }
  let(:property)   { create(:property, owner: owner, max_guests: 4) }
  let(:invitation) { create(:invitation, property: property, inviter: owner, from_date: "2027-02-01", to_date: "2027-02-05") }

  context "when not signed in" do
    it "saves token and redirects to signup" do
      get invitation_path(invitation.token)
      expect(response).to redirect_to(new_user_registration_path)
      expect(session[:invitation_token]).to eq(invitation.token)
    end
  end

  context "when signed in as a guest" do
    let(:guest) { create(:user) }
    before { sign_in guest }

    it "accepts and creates a confirmed booking" do
      post accept_invitation_path(invitation.token),
           params: { check_in: "2027-02-01", check_out: "2027-02-05", guests: 2 }
      booking = Booking.last
      expect(booking.status).to eq("confirmed")
      expect(booking.invitation).to eq(invitation)
      expect(invitation.reload).to be_accepted
    end
  end
end
```

Run: `bundle exec rspec spec/requests/invitations_spec.rb`.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "feat: invitation landing, accept flow, sign-in token preservation"
```

---

## Phase 8 — Settings

### Task 24: Settings controller

**Files:**
- Create: `app/controllers/settings_controller.rb`
- Create: `app/views/settings/show.html.erb`
- Modify: `config/routes.rb`

- [ ] **Step 1: Routes**

In `config/routes.rb`:

```ruby
get   "/settings", to: "settings#show",   as: :settings
patch "/settings", to: "settings#update"
```

- [ ] **Step 2: Controller**

`app/controllers/settings_controller.rb`:

```ruby
class SettingsController < ApplicationController
  layout "dashboard"
  before_action :authenticate_user!

  def show; end

  def update
    if current_user.update(settings_params)
      redirect_to settings_path, notice: "Settings updated."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def settings_params
    params.require(:user).permit(:name, :email, :homeowner, :guest)
  end
end
```

- [ ] **Step 3: View**

`app/views/settings/show.html.erb`:

```erb
<h1 class="text-2xl font-semibold">Settings</h1>
<%= form_with model: current_user, url: settings_path, method: :patch, class: "mt-4 max-w-xl space-y-4" do |f| %>
  <% if current_user.errors.any? %>
    <div class="rounded bg-red-100 p-3 text-red-800"><%= current_user.errors.full_messages.to_sentence %></div>
  <% end %>
  <div><%= f.label :name %><%= f.text_field :name, class: "mt-1 w-full rounded border p-2" %></div>
  <div><%= f.label :email %><%= f.email_field :email, class: "mt-1 w-full rounded border p-2" %></div>
  <fieldset><legend class="font-semibold">Roles</legend>
    <label class="mt-1 block"><%= f.check_box :homeowner %> Homeowner</label>
    <label class="mt-1 block"><%= f.check_box :guest %> Guest</label>
  </fieldset>
  <%= f.submit "Save", class: "rounded bg-[color:var(--accent)] px-4 py-2 text-[color:var(--accent-fg)]" %>
<% end %>
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat: settings page (name, email, role flags)"
```

---

## Phase 9 — Seed data

### Task 25: Seeds with PoC data

**Files:**
- Modify: `db/seeds.rb`

- [ ] **Step 1: Write idempotent seeds**

`db/seeds.rb`:

```ruby
# Idempotent — safe to run many times.
DEMO_PASSWORD = "password123"

homeowners_data = [
  { email: "sarah@example.com", name: "Sarah Mitchell" },
  { email: "james@example.com", name: "James Chen" }
]

guests_data = [
  { email: "emma@example.com",    name: "Emma Wilson" },
  { email: "michael@example.com", name: "Michael Brown" },
  { email: "lisa@example.com",    name: "Lisa Park" },
  { email: "david@example.com",   name: "David Kim" }
]

homeowners = homeowners_data.map do |h|
  User.find_or_create_by!(email: h[:email]) do |u|
    u.name = h[:name]
    u.homeowner = true
    u.guest = false
    u.password = DEMO_PASSWORD
  end
end

guests = guests_data.map do |g|
  User.find_or_create_by!(email: g[:email]) do |u|
    u.name = g[:name]
    u.homeowner = false
    u.guest = true
    u.password = DEMO_PASSWORD
  end
end

sarah, james = homeowners
emma, michael, lisa, david = guests

# Property data — mirrors ../home_sharing_platform/src/data/properties.ts (12 entries).
# Paste the full list below. Keep owners:
#   p1,p2,p3,p4,p5,p7,p8,p10,p12 -> sarah (h1)
#   p6,p9,p11 -> james (h2)

properties_data = [
  { owner: sarah, name: "Mountain Cabin", location: "Aspen, Colorado", property_type: "Cabin",
    beds: 3, baths: 2, max_guests: 6, lat: 39.1911, lng: -106.8175,
    image_url: "https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=800&h=600&fit=crop",
    description: "A cozy mountain retreat nestled among towering pines with breathtaking views of the Rockies.",
    amenities: ["WiFi","Fireplace","Hot Tub","Full Kitchen","Washer/Dryer","Parking","Ski Storage","Board Games"],
    house_rules: ["No smoking indoors","Quiet hours 10pm-8am","No pets","Max 6 guests","Remove shoes indoors"],
    departure_instructions: ["Strip all beds and leave linens in hamper","Run dishwasher","Take out trash to bear-proof bin","Lock all doors and windows","Set thermostat to 62°F"],
    access_info: "Front door code: 4829. Garage code: 7156.",
    wifi_password: "MountainView2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Plumber",     name: "Mike's Plumbing", phone: "(555) 234-5678" },
      { role: "Electrician", name: "Aspen Electric",  phone: "(555) 345-6789" },
      { role: "HVAC",        name: "Mountain Air Co", phone: "(555) 456-7890" }
    ]
  },
  # — continue here with the remaining 11 properties. See engineer note below for the copy-paste source.
]
```

> **Engineer note:** copy the remaining 11 entries from `../home_sharing_platform/src/data/properties.ts`, mapping `ownerId: 'h1'` → `sarah` and `'h2'` → `james`. Preserve all strings (including `°F`) and coordinates. The `guestCount`/`upcomingStays` from PoC are ignored (computed).

Continue the seeds file:

```ruby
properties_data.each do |pd|
  prop = Property.find_or_initialize_by(owner: pd[:owner], name: pd[:name])
  prop.assign_attributes(pd.except(:owner, :name, :service_contacts))
  prop.save!
  ServiceContact.where(property: prop).destroy_all
  pd[:service_contacts].each { |sc| prop.service_contacts.create!(sc) }
end

# Bookings — mirrors src/data/bookings.ts
bookings_data = [
  { property_name: "Mountain Cabin", guest: emma,    check_in: "2026-04-15", check_out: "2026-04-20",
    guests: 4, status: :confirmed, message: "Looking forward to the trip! We will arrive around 3pm.", waiver_accepted: true },
  { property_name: "Beach House",    guest: michael, check_in: "2026-05-01", check_out: "2026-05-05",
    guests: 6, status: :pending,   message: "Would love to bring the family for a long weekend!", waiver_accepted: true },
  # … rest from PoC (b3..b9)
]

bookings_data.each do |bd|
  prop = Property.find_by!(name: bd[:property_name])
  Booking.find_or_create_by!(property: prop, guest: bd[:guest], check_in: bd[:check_in]) do |b|
    b.check_out = bd[:check_out]
    b.guests = bd[:guests]
    b.status = bd[:status]
    b.message = bd[:message]
    b.waiver_accepted = bd[:waiver_accepted]
  end
end

# Invitations — mirrors src/data/invitations.ts
[
  { token: "inv-abc123", property_name: "Mountain Cabin",   inviter: sarah, guest_email: "emma@example.com",    guest_name: "Emma",    message: "Would love to have you at our cabin this spring!", from_date: "2026-04-15", to_date: "2026-04-20" },
  { token: "inv-def456", property_name: "Beach House",      inviter: sarah, guest_email: "michael@example.com", guest_name: "Michael", message: "The beach house is yours for the weekend!",          from_date: "2026-05-01", to_date: "2026-05-05" },
  { token: "inv-ghi789", property_name: "City Apartment",   inviter: james, guest_email: "lisa@example.com",    guest_name: "Lisa",    message: "Come visit NYC! The apartment is available.",         from_date: "2026-04-10", to_date: "2026-04-13" }
].each do |ivd|
  prop = Property.find_by!(name: ivd[:property_name])
  Invitation.find_or_create_by!(token: ivd[:token]) do |iv|
    iv.property     = prop
    iv.inviter      = ivd[:inviter]
    iv.guest_email  = ivd[:guest_email]
    iv.guest_name   = ivd[:guest_name]
    iv.message      = ivd[:message]
    iv.from_date    = ivd[:from_date]
    iv.to_date      = ivd[:to_date]
    iv.status       = :pending
  end
end

puts "Seeds: #{User.count} users, #{Property.count} properties, #{Booking.count} bookings, #{Invitation.count} invitations."
```

- [ ] **Step 2: Run seeds**

```bash
bin/rails db:seed
# Expected: "Seeds: 6 users, 12 properties, 9 bookings, 3 invitations."
```

- [ ] **Step 3: Commit**

```bash
git add db/seeds.rb
git commit -m "feat: seed demo data (2 homeowners, 4 guests, 12 props, 9 bookings, 3 invites)"
```

---

## Phase 10 — Docker and Railway

### Task 26: Dockerfile

**Files:**
- Create: `Dockerfile`, `.dockerignore`

- [ ] **Step 1: Dockerfile**

`Dockerfile`:

```dockerfile
# syntax=docker/dockerfile:1

ARG RUBY_VERSION=3.3.0
FROM ruby:${RUBY_VERSION}-slim AS base

ENV BUNDLE_PATH=/bundle \
    BUNDLE_WITHOUT=development:test \
    RAILS_ENV=production \
    RAILS_LOG_TO_STDOUT=1 \
    RAILS_SERVE_STATIC_FILES=1 \
    SECRET_KEY_BASE_DUMMY=1

RUN apt-get update -qq && apt-get install -y --no-install-recommends \
    build-essential curl libpq-dev libyaml-dev git pkg-config postgresql-client \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && npm i -g yarn@1.22.22 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# ---------- deps stage ----------
FROM base AS deps

COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4 --retry 3

COPY package.json yarn.lock* package-lock.json* ./
RUN if [ -f yarn.lock ]; then yarn install --frozen-lockfile; else npm ci; fi

# ---------- build stage ----------
FROM deps AS build
COPY . .
RUN bundle exec rake leaflet:icons \
 && bundle exec rails assets:precompile

# ---------- runtime ----------
FROM base AS runtime
RUN useradd --create-home --shell /bin/bash rails
USER rails

WORKDIR /app
COPY --from=build --chown=rails:rails /app /app
COPY --from=build --chown=rails:rails /bundle /bundle

EXPOSE 3000
ENTRYPOINT ["bundle", "exec"]
CMD ["rails", "server", "-b", "0.0.0.0", "-p", "3000"]
```

- [ ] **Step 2: .dockerignore**

```
.git
node_modules
tmp
log
spec
storage
.env*
.vercel
docs
```

- [ ] **Step 3: Build locally**

```bash
docker build -t home-sharing-rails .
# Expected: successful build through all stages.
```

- [ ] **Step 4: Commit**

```bash
git add Dockerfile .dockerignore
git commit -m "chore: multi-stage Dockerfile for prod"
```

---

### Task 27: docker-compose for local dev

**Files:**
- Create: `docker-compose.yml`

- [ ] **Step 1: Compose file**

`docker-compose.yml`:

```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
    volumes:
      - pgdata:/var/lib/postgresql/data
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      timeout: 5s
      retries: 5

  web:
    build: .
    command: >
      bash -lc "bin/rails db:prepare && bin/rails db:seed && bin/rails server -b 0.0.0.0 -p 3000"
    environment:
      DATABASE_URL: postgres://postgres:postgres@db:5432/home_sharing_production
      RAILS_ENV: production
      RAILS_LOG_TO_STDOUT: "1"
      RAILS_SERVE_STATIC_FILES: "1"
      SECRET_KEY_BASE: "dev-dummy-not-for-real-deploy"
    depends_on:
      db:
        condition: service_healthy
    ports:
      - "3000:3000"

volumes:
  pgdata: {}
```

- [ ] **Step 2: Smoke test**

```bash
docker compose up --build
# In another terminal:
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:3000/
# Expected: 200
docker compose down
```

- [ ] **Step 3: Commit**

```bash
git add docker-compose.yml
git commit -m "chore: docker-compose for local prod-image smoke test"
```

---

### Task 28: Railway config + README

**Files:**
- Create: `railway.json`, `README.md` (overwrite Rails default)

- [ ] **Step 1: railway.json**

```json
{
  "$schema": "https://railway.com/railway.schema.json",
  "build": {
    "builder": "DOCKERFILE",
    "dockerfilePath": "Dockerfile"
  },
  "deploy": {
    "startCommand": "bundle exec rails server -b 0.0.0.0 -p $PORT",
    "preDeployCommand": ["bundle exec rails db:prepare && bundle exec rails db:seed"],
    "healthcheckPath": "/up",
    "restartPolicyType": "ON_FAILURE",
    "restartPolicyMaxRetries": 3
  }
}
```

- [ ] **Step 2: README.md**

```markdown
# Home Sharing (Rails)

Rails port of the React PoC. Hotwire + Stimulus + Tailwind on Postgres.

## Local dev

```bash
bundle install
yarn install           # or `npm install`
bin/rails db:prepare
bin/rails db:seed
bin/dev                # starts rails + esbuild + tailwind watchers
```

Visit <http://localhost:3000>.

## Demo accounts (password: `password123`)

- `sarah@example.com` — homeowner
- `james@example.com` — homeowner
- `emma@example.com` — guest
- `michael@example.com` — guest
- `lisa@example.com` — guest
- `david@example.com` — guest

Demo invitation URLs:

- `/invitations/inv-abc123`
- `/invitations/inv-def456`
- `/invitations/inv-ghi789`

## Deploy to Railway

1. Create a new Railway project, link this repo.
2. Add a Postgres plugin — `DATABASE_URL` is set automatically.
3. Set `SECRET_KEY_BASE` (`bin/rails secret` to generate).
4. Railway reads `railway.json` — builds via Dockerfile, runs migrations + seeds pre-deploy.
5. First deploy: visit the generated URL, sign in with a demo account.

## Known limitations

- No email delivery at all (no SMTP). No password reset — forgotten passwords require a new account.
- Invitations are delivered manually (homeowner copies the link).
- Images stored as URL strings; no upload.
```

- [ ] **Step 3: Commit**

```bash
git add railway.json README.md
git commit -m "docs: Railway config + README with demo accounts and limitations"
```

---

## Phase 11 — Final polish

### Task 29: End-to-end sanity

- [ ] **Step 1: Full test run**

```bash
bundle exec rspec
# Expected: all specs pass (user, property, booking, invitation, public pages, homeowner props/bookings, guest bookings, invitations).
```

- [ ] **Step 2: Manual smoke flow**

With `bin/dev` running:

1. Sign up as a new guest + homeowner (both boxes) → redirected to homeowner root.
2. Create a property, add a service contact.
3. Invite yourself via the form, copy link, open in incognito → signup with a new email → accept → see booking under Guest > Bookings.
4. Toggle theme, reload — persists.
5. From the first homeowner account, visit `/dashboard/bookings`, decline a pending booking. Status updates in place via Turbo Stream.

- [ ] **Step 3: Commit anything incidental**

```bash
git status
git diff
# If something small needs fixing (typo, missing route), fix + commit:
git commit -am "fix: <describe>"
```

---

## Checklist of deliverables

- [ ] Rails app scaffolded, gems installed, DBs created (Tasks 1–4).
- [ ] `User` with role flags, Devise without email modules, registrations/sessions overrides (Tasks 5–8).
- [ ] `Property`, `ServiceContact`, `Booking`, `Invitation` with validations + specs (Tasks 9–11).
- [ ] Tailwind CSS variables + `modern`/`luxury` themes + toggle cookie (Tasks 12–13).
- [ ] Application + dashboard layouts (Task 14).
- [ ] Six public pages (Task 15).
- [ ] Homeowner namespace: dashboard, properties CRUD, invitations, bookings (Tasks 16–19).
- [ ] Guest namespace: dashboard, explore map, property detail + calendar, bookings (Tasks 20–22).
- [ ] Public invitation landing + accept flow (Task 23).
- [ ] Settings page (Task 24).
- [ ] Seeds mirroring PoC data (Task 25).
- [ ] Docker + Railway deploy + README (Tasks 26–28).
- [ ] Sanity pass (Task 29).
