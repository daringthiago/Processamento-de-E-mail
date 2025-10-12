module Parsers
  class PartnerBParser < BaseEmailParser   
    NAME_PATTERN = /Cliente:\s*(.+?)(?:\n|$)/i
    EMAIL_PATTERN = /Contato:\s*([^\s]+@[^\s]+)/i
    PHONE_PATTERN = /Tel:\s*([\d]+)/i
    PRODUCT_PATTERN = /Ref:\s*([A-Z0-9\-]+)/i
    SENDER_DOMAIN = 'parceirob.com'
    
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
