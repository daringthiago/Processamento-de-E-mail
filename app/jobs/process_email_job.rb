class ProcessEmailJob < ApplicationJob
  queue_as :email_processing
  
  retry_on StandardError, wait: 5.seconds, attempts: 3
  
  def perform(email_file_id)
    email_file = EmailFile.find(email_file_id)
    processing_log = email_file.processing_log
    
    Rails.logger.info "Processing email file: #{email_file.filename}"
    
    # Processa o email
    processor = Services::EmailProcessor.new(email_file)
    result = processor.process
    
    if result[:success]
      # Cria customer com dados extraídos
      customer = Customer.create!(result[:data])
      
      # Atualiza relacionamentos
      email_file.update!(customer: customer)
      processing_log.mark_as_success!(result[:data])
      
      Rails.logger.info "Email processed successfully: #{email_file.filename}"
    else
      processing_log.mark_as_failed!(result[:error])
      Rails.logger.error "Email processing failed: #{result[:error_message]}"
    end
    
  rescue StandardError => e
    processing_log.mark_as_failed!(e) if processing_log
    Rails.logger.error "Unexpected error processing email: #{e.message}"
    raise
  end
end
