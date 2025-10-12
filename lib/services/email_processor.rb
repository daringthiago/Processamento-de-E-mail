module Services
  class EmailProcessor
    attr_reader :email_file, :mail

    AVAILABLE_PARSERS = [
      Parsers::SupplierAParser,
      Parsers::PartnerBParser
    ].freeze
    
    def initialize(email_file)
      @email_file = email_file
      @mail = Mail.read_from_string(email_file.raw_content)
    end
    
    def process
      parser = determine_parser
      
      raise "No suitable parser found for this email" unless parser
      
      extracted_data = parser.parse
      
      update_sender
      
      {
        success: true,
        data: extracted_data,
        parser_used: parser.class.name
      }
      
    rescue StandardError => e
      {
        success: false,
        error: e,
        error_message: e.message
      }
    end
    
    private
    
    def determine_parser
      parser_class = AVAILABLE_PARSERS.find { |p| p.can_parse?(mail) }
      
      return nil unless parser_class
      
      parser_class.new(mail)
    end
    
    def update_sender
      sender_email = mail.from.first
      sender_domain = sender_email.split('@').last
      
      email_file.processing_log.update(sender: sender_domain)
    end
  end
end
