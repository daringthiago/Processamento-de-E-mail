module Parsers
  class PartnerBParser < BaseEmailParser   
   SENDER_DOMAIN = 'parceiroB.com'
    
    # Padrões regex ajustados para arquivos de e-mails reais
    NAME_PATTERN = /(?:Cliente|Nome(?:\s+do\s+cliente)?|Nome\s+completo):\s*(.+?)(?:\n|$)/i
    EMAIL_PATTERN = /E-?mail(?:\s+de\s+contato)?:\s*([^\s]+@[^\s]+)/i
    PHONE_PATTERN = /Telefone:\s*([\d\s\(\)\-\+]+)/i
    PRODUCT_PATTERN = /(?:Produto(?:\s+de\s+interesse)?|Código\s+do\s+produto):\s*(PROD-\d+)/i
    
    def self.can_parse?(mail_object)
      mail_object.from.any? { |email| email.include?(SENDER_DOMAIN) }
    end
    
    protected
    
    def extract_name
      match = body.match(NAME_PATTERN)
      match&.captures&.first&.strip
    end
    
    def extract_email
      match = body.match(EMAIL_PATTERN)
      email = match&.captures&.first
      sanitize_email(email)
    end
    
    def extract_phone
      match = body.match(PHONE_PATTERN)
      phone = match&.captures&.first
      sanitize_phone(phone)
    end
    
    def extract_product_code
      match = body.match(PRODUCT_PATTERN)
      match&.captures&.first&.strip
    end
  end
end