# syntax=docker/dockerfile:1

ARG RUBY_VERSION=3.4.7
FROM ruby:${RUBY_VERSION}-slim AS base

ENV BUNDLE_PATH=/bundle \
    BUNDLE_WITHOUT=development:test \
    RAILS_ENV=production \
    RAILS_LOG_TO_STDOUT=1 \
    RAILS_SERVE_STATIC_FILES=1 \
    SECRET_KEY_BASE_DUMMY=1

RUN apt-get update -qq && apt-get install -y --no-install-recommends \
    build-essential curl libpq-dev libyaml-dev git pkg-config postgresql-client ca-certificates gnupg \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update && apt-get install -y --no-install-recommends nodejs \
    && npm i -g yarn@1.22.22 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# ---------- deps ----------
FROM base AS deps

COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4 --retry 3

COPY package.json yarn.lock* package-lock.json* ./
RUN if [ -f yarn.lock ]; then yarn install --frozen-lockfile; else npm ci; fi

# ---------- build ----------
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
