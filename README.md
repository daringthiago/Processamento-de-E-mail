# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...


# Verificar se tem porta do postrgreSQL
sudo lsof -i :6379

# Para o redis ou matar o pid
sudo systemctl stop redis

sudo lsof -i :6379
sudo kill PID


# Buildar as imagens
docker-compose build

# Criar o banco de dados
docker-compose run --rm web rails db:create

# Subir todos os serviços
docker-compose up

 
# Ver logs
docker-compose logs -f

# Logs específicos
docker-compose logs -f sidekiq
docker-compose logs -f web

# Executar comandos
docker-compose exec web rails console
docker-compose exec web rails db:migrate
docker-compose exec web bash

# Parar
docker-compose down

# Rebuild após mudanças no Gemfile
docker-compose build web sidekiq
docker-compose up
