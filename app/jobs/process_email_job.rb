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
      # Busca ou cria customer (evita duplicação)
      customer = find_or_create_customer(result[:data])
      
      # Atualiza
      email_file.update(customer: customer)
      processing_log.mark_as_success!(result[:data])
      
      Rails.logger.info "Email processed successfully: #{email_file.filename} -> Customer: #{customer.id}"
    else
      processing_log.mark_as_failed!(result[:error])
      Rails.logger.error "Email processing failed: #{result[:error_message]}"
    end
    
  rescue StandardError => e
    processing_log.mark_as_failed!(e) if processing_log
    Rails.logger.error "Unexpected error processing email: #{e.message}"
    raise
  end

  private

  def find_or_create_customer(data)
    # Tenta encontrar por email
    if data[:email].present?
      customer = Customer.find_by(email: data[:email])
      
      if customer
        # Atualiza dados existentes (caso tenham mudado)
        customer.update(
          name: data[:name],
          phone: data[:phone] || customer.phone,
          product_code: data[:product_code] || customer.product_code,
          subject: data[:subject] || customer.subject
        )
        Rails.logger.info "Customer found by email: #{customer.id}"
        return customer
      end
    end
    
    # Tenta por telefone
    if data[:phone].present?
      customer = Customer.find_by(phone: data[:phone])
      
      if customer
        customer.update(
          name: data[:name],
          email: data[:email] || customer.email,
          product_code: data[:product_code] || customer.product_code,
          subject: data[:subject] || customer.subject
        )
        Rails.logger.info "Customer found by phone: #{customer.id}"
        return customer
      end
    end
    
    # Se não encontrou, cria novo
    customer = Customer.create(data)
    Rails.logger.info "New customer created: #{customer.id}"
    customer
  end
end
