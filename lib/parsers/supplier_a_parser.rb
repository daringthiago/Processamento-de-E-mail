module Parsers
  class SupplierAParser < BaseEmailParser 
    SENDER_DOMAIN = 'fornecedorA.com'
    
    # Ajustar padrões conforme o formato real dos e-mails
    NAME_PATTERN = /Nome(?:\s+do\s+cliente)?:\s*(.+?)(?:\n|$)/i
    EMAIL_PATTERN = /E-?mail(?:\s+de\s+contato)?:\s*([^\s]+@[^\s]+)/i
    PHONE_PATTERN = /Telefone:\s*([\d\s\(\)\-\+]+)/i

    PRODUCT_IN_SUBJECT = /Produto\s+([A-Z0-9]+)/i
    PRODUCT_IN_BODY = /(?:produto|código).*?([A-Z0-9]{3,})/i
    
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
      # Proteção contra subject nil
      return nil unless mail.subject.present?
      
      match = mail.subject.match(PRODUCT_IN_SUBJECT)
      return match.captures.first.strip if match
      
      return nil unless body.present?
      
      match = body.match(PRODUCT_IN_BODY)
      match&.captures&.first&.strip
    end
  end
end