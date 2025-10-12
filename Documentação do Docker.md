# Comandos Docker - Email Extractor

## Setup Inicial

### Primeira vez no projeto:
make setup

Este comando irá:
- Buildar as imagens Docker
- Instalar as gems
- Criar o banco de dados
- Rodar migrations

---

## Comandos Diários

### Iniciar o projeto:
make up # Inicia com logs visíveis
make upd # Inicia em background (daemon)

### Parar o projeto:
make down # Para todos os containers

### Ver logs:
make logs # Todos os logs
make logs-web # Apenas web
make logs-sidekiq # Apenas sidekiq

### Acessar console Rails:
make console # ou make c

### Acessar shell do container:
make shell # ou make bash

---

## Database

### Migrations:
make db-migrate # Roda migrations
make db-rollback # Desfaz última migration
make db-reset # Reseta banco completo
make db-seed # Popula com seeds

### Criar/Dropar:
make db-create # Cria banco
make db-drop # Deleta banco

---

## Testing

### Rodar testes:
make test # Todos os testes
make test-models # Apenas models
make test-jobs # Apenas jobs
make test-controllers # Apenas controllers


### Teste específico:
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/models/customer_spec.rb

---

## Debugging

### Ver containers rodando:
make ps

### Acessar console:
make console

Dentro do console:
Customer.count
ProcessingLog.all


### Ver rotas:
make routes

---

## Manutenção

### Instalar gems:
make install # ou make bundle


### Rebuild containers:
make build # Build normal
make rebuild # Build sem cache

### Reiniciar containers:
make restart

### Limpar volumes e imagens:
make clean # Limpeza básica
make clean-all # Remove TUDO (cuidado!)
---

## Comandos Úteis

### Gerar código:
make generate model=Customer
make g controller=Customers

### Sidekiq:
make sidekiq-restart
make sidekiq-logs

### Assets:
make assets-precompile
make assets-clean

---

## Atalhos Mais Usados

| Comando | Descrição |
|---------|-----------|
| `make up` | Inicia projeto |
| `make down` | Para projeto |
| `make c` | Console Rails |
| `make shell` | Bash no container |
| `make db-migrate` | Roda migrations |
| `make test` | Roda testes |
| `make logs` | Ver logs |

---

##  Troubleshooting

### Container não inicia:
make down
make clean
make build
make up

### Erro de gems:
make install
make restart

### Banco não conecta:
make down
docker volume rm email_extractor_postgres_data
make setup


### Como Usar


make help           # Ver todos os comandos
make setup          # Setup inicial
make up             # Iniciar projeto
make console        # Rails console
make db-migrate     # Migrations
make test           # Rodar testes