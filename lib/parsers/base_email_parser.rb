module Parsers
  class BaseEmailParser
    attr_reader :mail, :body
    
    def initialize(mail_object)
      @mail = mail_object
      @body = extract_body
    end
    
    def parse
      data = {
        name: extract_name,
        email: extract_email,
        phone: extract_phone,
        product_code: extract_product_code,
        subject: mail.subject
      }
      
      validate_data!(data)
      
      # Remove valores nil
      data.compact
    end
    
    # Métodos abstratos
    def extract_name
      raise NotImplementedError, "#{self.class} must implement #extract_name"
    end
    
    def extract_email
      raise NotImplementedError, "#{self.class} must implement #extract_email"
    end
    
    def extract_phone
      raise NotImplementedError, "#{self.class} must implement #extract_phone"
    end
    
    def extract_product_code
      raise NotImplementedError, "#{self.class} must implement #extract_product_code"
    end
    
    def self.can_parse?(mail_object)
      raise NotImplementedError, "#{self} must implement .can_parse?"
    end
    
    protected
    
    def validate_data!(data)
      raise ArgumentError, "Nomer em branco!" if data[:name].blank?

      raise ArgumentError, "Telefone em branco!" if data[:phone].present?

      raise ArgumentError, "E-mail em branco!" if data[:email].present?
    end
    
    private
    
    def extract_body
      if mail.multipart?
        mail.text_part&.decoded || mail.html_part&.decoded || ''
      else
        mail.body.decoded
      end
    rescue
      mail.body.to_s
    end
    
    def sanitize_phone(phone_string)
      return nil if phone_string.blank?

      phone_string.gsub(/[^\d]/, '')
    end
    
    def sanitize_email(email_string)
      return nil if email_string.blank?
      email_string.strip.downcase
    end
  end
end
