COMPOSE=docker compose -f docker-compose.dev.yml

.PHONY: build up down bundle-install

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up

down:
	$(COMPOSE) down

bundle-install:
	$(COMPOSE) run --rm api bundle install

migration:
	$(COMPOSE) run --rm api bundle exec rails g migration $(name)

migrate:
	$(COMPOSE) run --rm api bundle exec rails db:migrate

rollback:
	$(COMPOSE) run --rm api bundle exec rails db:rollback

console:
	$(COMPOSE) run --rm api bundle exec rails c

lint:
	$(COMPOSE) run --rm api bundle exec rubocop

test:
	$(COMPOSE) run --rm api bundle exec rspec

undercover:
	$(COMPOSE) run --rm api bundle exec undercover -s coverage/undercover.json --compare origin/main

setup-test:
	$(COMPOSE) run --rm -e RAILS_ENV=test api bundle exec rails db:prepare

routes:
	$(COMPOSE) run --rm api bundle exec rails routes

exec:
	$(COMPOSE) run --rm api bundle exec $(command)