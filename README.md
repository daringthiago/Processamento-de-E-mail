# Email Extractor Challenge

Sistema Ruby on Rails para processar arquivos `.eml` (e-mails) e extrair informações estruturadas, salvando os resultados em banco de dados.

## Índice

- [Tecnologias Utilizadas](#-tecnologias-utilizadas)
- [Arquitetura do Sistema](#-arquitetura-do-sistema)
- [Instalação e Configuração](#-instalação-e-configuração)
- [Uso do Sistema](#-uso-do-sistema)
- [Como Enviar um E-mail para Processamento](#-como-enviar-um-e-mail-para-processamento)
- [Como Visualizar os Resultados](#-como-visualizar-os-resultados)
- [Testes](#-testes)
- [Comandos Docker](#-comandos-docker)
- [Troubleshooting](#-troubleshooting)

---

## Tecnologias Utilizadas

- **Ruby**: 3.3.1
- **Rails**: 7.2.2
- **PostgreSQL**: 15
- **Redis**: 7.2
- **Sidekiq**: 7.2 (Background Jobs)
- **Docker & Docker Compose**
- **RSpec**: Framework de testes
- **Bootstrap**: 5.3 (Interface web)
- **Annotate**

---

## Arquitetura do Sistema

Sistema para processamento de e-mails:

### Componentes Principais

1. **EmailProcessor**: Classe orquestradora que recebe arquivos `.eml` e delega para o parser apropriado baseado no remetente
2. **BaseEmailParser**: Classe abstrata que define a estrutura comum para todos os parsers
3. **Parsers Específicos**: Implementações concretas para diferentes formatos de e-mail
4. **Background Jobs**: Processamento assíncrono via Sidekiq
5. **ProcessingLog**: Sistema de logs persistentes para auditoria

### Models

Customer (Dados extraídos)
ProcessingLog (Logs de processamento)
EmailFile (Armazenamento dos .eml)

---

## Instalação e Configuração

### 1. Clone o Repositório

git clone https://github.com/seu-usuario/email_extractor.git
cd email_extractor


### 2. Verificar Portas Disponíveis
Antes de iniciar, certifique-se de que as portas necessárias estão livres:

#### PostgreSQL (porta 5432)
sudo lsof -i :5432

#####  Se estiver em uso, pare o serviço:
sudo systemctl stop postgresql

#### Redis (porta 6379)
sudo lsof -i :6379

##### Se estiver em uso:
sudo systemctl stop redis

##### Ou mate o processo:
sudo kill -9 PID

#### Rails (porta 3000)
sudo lsof -i :3000


### 3. Setup Inicial

#### Usando Make
make setup

Este comando irá:
- Buildar as imagens Docker
- Instalar todas as gems
- Criar o banco de dados
- Executar as migrations
- Configurar o ambiente

#### Manualmente
Buildar as imagens
docker-compose build

Instalar gems
docker-compose run --rm web bundle install

Criar banco de dados
docker-compose run --rm web rails db:create

Rodar migrations
docker-compose run --rm web rails db:migrate

### 4. Iniciar o Sistema
make up
ou
docker-compose up


Acesse: [http://localhost:3000](http://localhost:3000)

---

## Uso do Sistema

### Interface Web

1. Acesse `http://localhost:3000`
2. Faça upload de um arquivo `.eml`
3. O sistema processará em background via Sidekiq
4. Visualize os resultados extraídos e logs de processamento

### Console Rails
make console
ou
docker-compose exec web bundle exec rails console


### Exemplos de Uso no Console
Ver total de clientes cadastrados
Customer.count

Ver logs de processamento
ProcessingLog.recent.limit(10)

Ver processamentos bem-sucedidos
ProcessingLog.successful.count

Ver processamentos com erro
ProcessingLog.failed.each do |log|
puts "#{log.filename}: #{log.error_message}"
end

Processar email manualmente
ProcessEmailJob.perform_now("caminho/para/arquivo.eml")

---

## Como Enviar um E-mail para Processamento

### Opção 1: Via Interface Web (Recomendado)

1. **Acesse a aplicação**: http://localhost:3000
2. **Clique em "Enviar Email"** no menu superior
3. **Selecione um arquivo .eml** do seu computador
4. **Clique em "Enviar e Processar"**
5. **Aguarde o processamento**: O sistema redirecionará automaticamente para a página de detalhes
6. **Acompanhe o status**: 
   - **Pending**: Aguardando processamento
   - **Success**: Processado com sucesso
   - **Failed**: Erro no processamento

### Opção 2: Via Console Rails

Entrar no console
make console

Criar um EmailFile a partir de arquivo local
content = File.read('/caminho/para/seu/email.eml')
log = ProcessingLog.create!(filename: 'email.eml', status: 'pending')
email = EmailFile.create!(
  filename: 'email.eml',
  raw_content: content,
  processing_log: log
)

Processar imediatamente (síncrono)
ProcessEmailJob.perform_now(email.id)

Ou processar em background (assíncrono)
ProcessEmailJob.perform_later(email.id)

**Para Mais informações acesse: Documentação do Projeto.md**

---

## Testes

### Rodar Todos os Testes.
make test
ou
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec

### Testes Específicos
Apenas models
make test-models

Apenas jobs
make test-jobs

Apenas controllers
make test-controllers

Arquivo específico
docker-compose run --rm -e RAILS_ENV=test web bundle exec rspec spec/models/customer_spec.rb


---

## Comandos Docker

### Comandos Básicos

| Comando           | Descrição                          |
|-------------------|------------------------------------|
| `make up`         | Inicia todos os containers         |
| `make down`       | Para todos os containers           |
| `make build`      | Builda as imagens                  |
| `make logs`       | Mostra logs de todos os serviços   |
| `make console`    | Abre Rails console                 |
| `make shell`      | Abre bash no container             |

### Database

| Comando            | Descrição                          |
|--------------------|------------------------------------|
| `make db-create`   | Cria o banco de dados              |
| `make db-migrate`  | Executa migrations                 |
| `make db-rollback` | Desfaz última migration            |
| `make db-reset`    | Reseta banco completo              |
| `make db-seed`     | Popula banco com seeds             |

### Desenvolvimento

| Comando            | Descrição                          |
|--------------------|------------------------------------|
| `make routes`      | Mostra todas as rotas              |
| `make install`     | Instala gems (bundle install)      |
| `make annotate`    | Atualiza anotações dos models      |

### Sidekiq

| Comando              | Descrição                       |
|----------------------|---------------------------------|
| `make logs-sidekiq`  | Mostra logs do Sidekiq          |
| `make sidekiq-restart` | Reinicia Sidekiq              |

Para mais comandos, consulte a **(Documentação do Docker.md)**.

---

## Troubleshooting

### Container não inicia

make down
make clean
make build
make up

### Erro nas migrations

make db-drop
make db-create
make db-migrate

### Limpar tudo e recomeçar

make clean-all
make setup

---

##  Autor

**Thiago Disce**

- GitHub: (https://github.com/daringthiago)

- **Documentação do Projeto.md**: Detalhes de implementação e decisões arquiteturais

