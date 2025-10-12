module Parsers
  class SupplierAParser < BaseEmailParser
    NAME_PATTERN = /Nome:\s*(.+?)(?:\n|$)/i
    EMAIL_PATTERN = /E-?mail:\s*([^\s]+@[^\s]+)/i
    PHONE_PATTERN = /Telefone:\s*([\d\s\(\)\-]+)/i
    PRODUCT_PATTERN = /Produto:\s*([A-Z0-9\-]+)/i
    SENDER_DOMAIN = 'fornecedora.com.br'
    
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
