# Documentação do Projeto - Email Extractor
Sistema para processamento automatizado de e-mails no formato `.eml`, com extração de dados estruturados e armazenamento em banco de dados PostgreSQL.

# Model Customer -- Salvar dados do customer
docker-compose run --rm web rails generate model Customer \
  name:string \
  email:string \
  phone:string \
  product_code:string \
  subject:string

# Model ProcessingLog - Salvar dados do processamento dos arquivos
docker-compose run --rm web rails generate model ProcessingLog \
  filename:string \
  status:string \
  sender:string \
  extracted_data:jsonb \
  error_message:text \
  processed_at:datetime

# Model EmailFile - Salvar arquivos
docker-compose run --rm web rails generate model EmailFile \
  filename:string \
  raw_content:text \
  customer:references \
  processing_log:references

# Como Adicionar Novos Parsers

## Visão Geral

A arquitetura do Email Extractor, permite adicionar novos parsers em **3 passos simples** sem modificar código existente.

## Pré-requisitos

- Arquivo `.eml` de exemplo do novo fornecedor
- Identificar padrão do email (regex necessários)
- Identificar domínio do remetente

---

## Passo a Passo

### Passo 1: Analisar o Email

Vamos supor que você recebeu emails de um novo parceiro: **Parceiro C** (`contato@teste.com.br`)

**Exemplo de email recebido:**

From: vendas@parceiroc.com.br
To: sistema@example.com
Subject: Lead - Código XYZ789

Olá,

Dados do interessado:

Nome Completo: Carlos Alberto

Contato: carlos@email.com

Fone: 85 99999-8888

Interesse: XYZ789

Att,
Parceiro C


**Identifique os padrões:**
- Nome: `Nome Completo: (.+)`
- Email: `Contato: (.+@.+)`
- Telefone: `Fone: ([\d\s\-]+)`
- Produto: `Interesse: ([A-Z0-9]+)`
- Domínio: `parceiroc.com.br`

---

### Passo 2: Criar o Parser

Crie o arquivo **`lib/parsers/partner_c_parser.rb`**:

module Parsers
  class PartnerCParser < BaseEmailParser

    # Define o domínio que identifica este parser
    SENDER_DOMAIN = 'parceiroc.com.br'

    # Padrões regex específicos para Parceiro C
    NAME_PATTERN = /Nome Completo:\s*(.+?)(?:\n|$)/i
    EMAIL_PATTERN = /Contato:\s*([^\s]+@[^\s]+)/i
    PHONE_PATTERN = /Fone:\s*([\d\s\-]+)/i
    PRODUCT_PATTERN = /Interesse:\s*([A-Z0-9]+)/i

    # Método que identifica se este parser pode processar o email
    def self.can_parse?(mail_object)
      mail_object.from.any? { |email| email.include?(SENDER_DOMAIN) }
    end

    protected

    # Extrai o nome do cliente
    def extract_name
      match = body.match(NAME_PATTERN)
      match&.captures&.first&.strip
    end

    # Extrai o email do cliente
    def extract_email
      match = body.match(EMAIL_PATTERN)
      email = match&.captures&.first
      sanitize_email(email)
    end

    # Extrai o telefone do cliente
    def extract_phone
      match = body.match(PHONE_PATTERN)
      phone = match&.captures&.first
      sanitize_phone(phone)
    end

    # Extrai o código do produto
    def extract_product_code
      match = body.match(PRODUCT_PATTERN)
      match&.captures&.first&.strip
    end
  end
end


---

### Passo 3: Registrar o Parser

Edite **`lib/services/email_processor.rb`** e adicione o novo parser ao array:

module Services
  class EmailProcessor
    attr_reader :email_file, :mail

    # Registro de parsers disponíveis
    AVAILABLE_PARSERS = [
      Parsers::SupplierAParser,
      Parsers::PartnerBParser,
      Parsers::PartnerCParser  # ← ADICIONE AQUI
    ].freeze

    # ... resto do código permanece igual
  end
end

Seu novo parser já está funcionando. Nenhuma outra mudança é necessária!

---

## Como Visualizar os Resultados

### 1. Dashboard Principal

**URL**: http://localhost:3000 ou http://localhost:3000/dashboard

O dashboard exibe:

- **Total de Emails**: Quantidade total de e-mails recebidos
- **Clientes Cadastrados**: Número de clientes únicos extraídos
- **Processados com Sucesso**: E-mails processados sem erros
- **Com Erro**: E-mails que falharam no processamento
- **Taxa de Sucesso**: Percentual de sucesso em formato visual
- **Últimos Processamentos**: Tabela com os 10 últimos e-mails processados
- **Últimos Clientes**: Lista dos 5 clientes mais recentes

### 2. Visualizar Clientes

**URL**: http://localhost:3000/customers

Funcionalidades:
- **Lista completa** de todos os clientes cadastrados
- **Busca por nome ou email**
- **Paginação** (20 clientes por página)
- **Detalhes do cliente**: Clique em "Ver Detalhes"

**Informações exibidas**:
- Nome completo
- E-mail (com link mailto)
- Telefone formatado
- Código do produto de interesse
- Data/hora de cadastro
- Emails associados

### 3. Visualizar Detalhes de um Cliente

**URL**: http://localhost:3000/customers/:id

Exibe:
- **Informações de Contato**
  - Nome, email, telefone
  - Data de cadastro
  
- **Produto de Interesse**
  - Código do produto solicitado

- **E-mails Recebidos**
  - Lista de todos os e-mails deste cliente
  - Link para visualizar cada e-mail
  - Status do processamento

### 4. Visualizar Logs de Processamento

**URL**: http://localhost:3000/processing_logs

Funcionalidades:
- **Estatísticas rápidas**: Cards com total de sucessos, falhas e pendentes
- **Filtros**:
  - Por status (Todos, Sucesso, Falha, Pendente)
  - Por remetente (domínio)
- **Paginação** (20 logs por página)

**Informações exibidas**:
- ID do log
- Nome do arquivo
- Remetente (domínio)
- Status (colorido por tipo)
- Data/hora de processamento
- Data/hora de criação

### 5. Visualizar Detalhes de um Log

**URL**: http://localhost:3000/processing_logs/:id

Exibe:
- **Status do Processamento**
  - Status atual (success/failed/pending)
  - Nome do arquivo
  - Remetente identificado
  - Timestamps de criação e processamento
  
- **Mensagem de Erro** (se houver)
  - Detalhes completos do erro

- **Dados Extraídos**
  - Nome, email, telefone, produto
  - Assunto do e-mail

- **E-mail Associado**
  - Link para visualizar o e-mail completo
  - Cliente criado a partir deste e-mail

- **Dados (JSON)**
  - Visualização formatada dos dados extraídos

### 6. Visualizar Detalhes de um E-mail

**URL**: http://localhost:3000/email_files/:id

Exibe:
- **Informações do E-mail**
  - Nome do arquivo
  - Data/hora de upload
  - Status do processamento

- **Cliente Associado**
  - Dados do cliente criado
  - Link para visualizar perfil completo

- **Log de Processamento**
  - Status detalhado
  - Mensagens de erro (se houver)

- **Reprocessar** (se falhou)
  - Botão para tentar processar novamente

- **Conteúdo**
  - Visualização do arquivo .eml original

### 7. Monitorar Sidekiq

**URL**: http://localhost:3000/sidekiq

Interface do Sidekiq para monitorar:
- **Jobs em execução**
- **Fila de processamento**
- **Jobs processados**
- **Jobs com falha**
- **Estatísticas de performance**
