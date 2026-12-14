SHELL := /bin/sh

COMPOSE := docker compose
WEB := $(COMPOSE) exec web
WEB_T := $(COMPOSE) exec -T web
MANAGE := $(WEB) python manage.py
MANAGE_T := $(WEB_T) python manage.py

.DEFAULT_GOAL := help

.PHONY: help build up down restart logs shell dbshell migrate migrations seed loaddata superuser nltk-data test lint format format-check migrations-check check deploy-check clean

help:
	@echo "Trackly development commands"
	@echo ""
	@echo "  make build         Build Docker images"
	@echo "  make up            Start services"
	@echo "  make down          Stop services"
	@echo "  make restart       Restart services"
	@echo "  make logs          Follow web logs"
	@echo "  make shell         Open Django shell"
	@echo "  make dbshell       Open Django database shell"
	@echo "  make migrate       Apply database migrations"
	@echo "  make migrations    Create Django migrations"
	@echo "  make seed          Seed deterministic showcase demo data"
	@echo "  make loaddata FIXTURE=path/to/fixture.json Load a Django fixture"
	@echo "  make superuser     Create a Django superuser"
	@echo "  make nltk-data     Download NLTK runtime data inside the web container"
	@echo "  make test          Run pytest"
	@echo "  make lint          Run Ruff"
	@echo "  make format        Format with Black and Ruff"
	@echo "  make format-check  Check formatting"
	@echo "  make migrations-check Check for missing migrations"
	@echo "  make deploy-check  Run Django production deploy check"
	@echo "  make check         Run lint, format-check, migrations check, deploy check, and tests"
	@echo "  make clean         Remove Python and test cache files"

build:
	$(COMPOSE) build

up:
	./scripts/sync-local-db-password.sh
	$(COMPOSE) up

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

logs:
	$(COMPOSE) logs -f web

shell:
	$(MANAGE) shell

dbshell:
	$(MANAGE) dbshell

migrate:
	$(MANAGE) migrate

migrations:
	$(MANAGE) makemigrations

seed:
	$(MANAGE_T) seed_demo_data

loaddata:
ifndef FIXTURE
	$(error Provide a fixture path with make loaddata FIXTURE=path/to/fixture.json)
endif
	$(MANAGE_T) loaddata $(FIXTURE)

superuser:
	$(MANAGE) createsuperuser

nltk-data:
	$(WEB_T) python -m nltk.downloader -d /usr/local/share/nltk_data punkt punkt_tab wordnet omw-1.4 stopwords

test:
	$(WEB_T) pytest

lint:
	$(WEB_T) python -m ruff check .

format:
	$(WEB_T) python -m ruff check . --fix
	$(WEB_T) python -m black .

format-check:
	$(WEB_T) python -m black . --check

migrations-check:
	$(MANAGE_T) makemigrations --check --dry-run --settings=config.settings.test

deploy-check:
	$(COMPOSE) exec -T \
		-e DJANGO_SECRET_KEY=local-production-secret-key-with-enough-length-for-deploy-checks \
		-e DJANGO_DEBUG=False \
		-e DJANGO_ALLOWED_HOSTS=trackly.example.com \
		-e DJANGO_CSRF_TRUSTED_ORIGINS=https://trackly.example.com \
		-e DATABASE_URL=postgres://trackly_user:trackly_password@db:5432/trackly \
		web python manage.py check --deploy --settings=config.settings.production

check: lint format-check migrations-check deploy-check test

clean:
	find . -type d -name __pycache__ -prune -exec rm -rf {} +
	find . -type d -name .pytest_cache -prune -exec rm -rf {} +
	find . -type d -name .ruff_cache -prune -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete
