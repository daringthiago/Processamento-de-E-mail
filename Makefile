.PHONY: help up down build restart logs shell console bash db-create db-migrate db-rollback db-reset db-seed test routes install clean

# Cores para output
GREEN  := $(shell tput -Txterm setaf 2)
YELLOW := $(shell tput -Txterm setaf 3)
RESET  := $(shell tput -Txterm sgr0)

# Configurações
DOCKER_COMPOSE = docker-compose
WEB_SERVICE = web
SIDEKIQ_SERVICE = sidekiq

help: ## Mostra esta ajuda
	@echo ''
	@echo 'Comandos disponíveis:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  ${GREEN}%-20s${RESET} %s\n", $$1, $$2}'
	@echo ''

# ====================
# Docker Compose
# ====================

up: ## Inicia todos os containers
	$(DOCKER_COMPOSE) up

upd: ## Inicia containers em background
	$(DOCKER_COMPOSE) up -d

down: ## Para todos os containers
	$(DOCKER_COMPOSE) down

build: ## Builda as imagens
	$(DOCKER_COMPOSE) build

rebuild: ## Rebuild completo (sem cache)
	$(DOCKER_COMPOSE) build --no-cache

restart: ## Reinicia todos os containers
	$(DOCKER_COMPOSE) restart

logs: ## Mostra logs de todos os containers
	$(DOCKER_COMPOSE) logs -f

logs-web: ## Mostra logs do web
	$(DOCKER_COMPOSE) logs -f $(WEB_SERVICE)

logs-sidekiq: ## Mostra logs do sidekiq
	$(DOCKER_COMPOSE) logs -f $(SIDEKIQ_SERVICE)

ps: ## Lista containers rodando
	$(DOCKER_COMPOSE) ps

# ====================
# Shell & Console
# ====================

shell: ## Abre shell no container web
	$(DOCKER_COMPOSE) exec $(WEB_SERVICE) bash

bash: shell ## Alias para shell

console: ## Abre Rails console
	$(DOCKER_COMPOSE) exec $(WEB_SERVICE) bundle exec rails console

c: console ## Alias curto para console

# ====================
# Database
# ====================

db-create: ## Cria o banco de dados
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:create

db-migrate: ## Roda migrations
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:migrate

db-rollback: ## Desfaz última migration
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:rollback

db-reset: ## Reseta o banco (drop + create + migrate + seed)
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:reset

db-seed: ## Popula banco com seeds
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:seed

db-setup: ## Setup completo do banco
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:setup

db-drop: ## Deleta o banco de dados
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:drop

# ====================
# Rails Commands
# ====================

routes: ## Mostra todas as rotas
	$(DOCKER_COMPOSE) exec $(WEB_SERVICE) bundle exec rails routes

generate: ## Gera código
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails generate $(filter-out $@,$(MAKECMDGOALS))

g: generate ## Alias para generate

server: ## Inicia o servidor Rails
	$(DOCKER_COMPOSE) up $(WEB_SERVICE)

# ====================
# Gems & Dependencies
# ====================

install: ## Instala gems (bundle install)
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle install

bundle: install ## Alias para install

bundle-update: ## Atualiza gems
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle update

# ====================
# Testing
# ====================

test: ## Roda todos os testes
	$(DOCKER_COMPOSE) run --rm -e RAILS_ENV=test $(WEB_SERVICE) bundle exec rspec

test-models: ## Roda testes de models
	$(DOCKER_COMPOSE) run --rm -e RAILS_ENV=test $(WEB_SERVICE) bundle exec rspec spec/models

test-jobs: ## Roda testes de jobs
	$(DOCKER_COMPOSE) run --rm -e RAILS_ENV=test $(WEB_SERVICE) bundle exec rspec spec/jobs

test-controllers: ## Roda testes de controllers
	$(DOCKER_COMPOSE) run --rm -e RAILS_ENV=test $(WEB_SERVICE) bundle exec rspec spec/controllers

spec: test ## Alias para test

# ====================
# Limpeza
# ====================

clean: ## Remove containers, volumes e imagens não usados
	$(DOCKER_COMPOSE) down -v --remove-orphans
	docker system prune -f

clean-all: ## Remove TUDO (cuidado!)
	$(DOCKER_COMPOSE) down -v --rmi all --remove-orphans
	docker system prune -af

# ====================
# Limpeza Avançada
# ====================

clean-containers: ## Remove todos os containers do projeto
	docker-compose down -v --remove-orphans
	docker container prune -f

clean-volumes: ## Remove volumes do projeto
	docker volume rm email_extractor_postgres_data email_extractor_redis_data || true
	docker volume prune -f

clean-images: ## Remove imagens do projeto
	docker rmi -f $$(docker images | grep email_extractor | awk '{print $$3}') || true

clean-deep: ## Limpeza profunda (CUIDADO!)
	$(DOCKER_COMPOSE) down -v --remove-orphans
	docker container prune -f
	docker volume prune -f
	docker image prune -af
	docker network prune -f
	@echo "Limpeza completa! Execute 'make build' e depois 'make up'"

reset: clean-deep build ## Reset completo do projeto
	@echo "Projeto resetado! Execute 'make up'"

# ====================
# Debug
# ====================

attach: ## Conecta ao debugger do container web
	@echo "Conectando ao debugger... Use Ctrl+P, Ctrl+Q para sair"
	docker attach email_extractor_web_1

# ====================
# Sidekiq
# ====================

sidekiq-restart: ## Reinicia Sidekiq
	$(DOCKER_COMPOSE) restart $(SIDEKIQ_SERVICE)

sidekiq-logs: logs-sidekiq ## Mostra logs do Sidekiq

# ====================
# Produção/Assets
# ====================

assets-precompile: ## Precompila assets
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails assets:precompile

assets-clean: ## Limpa assets
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails assets:clean

# ====================
# Cache
# ====================

cache-info: ## Mostra informações do cache
	$(DOCKER_COMPOSE) exec web bundle exec rails cache:info

cache-clear: ## Limpa todo o cache
	$(DOCKER_COMPOSE) exec web bundle exec rails cache:clear

cache-clear-dashboard: ## Limpa cache do dashboard
	$(DOCKER_COMPOSE) exec web bundle exec rails cache:clear_dashboard


# ====================
# Setup Inicial
# ====================

setup: ## Setup completo do projeto
	@echo "${GREEN}Buildando imagens...${RESET}"
	$(DOCKER_COMPOSE) build
	@echo "${GREEN}Instalando gems...${RESET}"
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle install
	@echo "${GREEN}Criando banco de dados...${RESET}"
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:create
	@echo "${GREEN}Rodando migrations...${RESET}"
	$(DOCKER_COMPOSE) run --rm $(WEB_SERVICE) bundle exec rails db:migrate
	@echo "${GREEN}Setup completo! Use 'make up' para iniciar${RESET}"

%:
	@:
