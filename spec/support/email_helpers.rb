module EmailHelpers
  # Gera email no formato Fornecedor A
  def generate_fornecedor_a_email(options = {})
    name = options[:name] || Faker::Name.name
    email = options[:email] || Faker::Internet.email
    phone = options[:phone] || Faker::PhoneNumber.cell_phone.gsub(/\D/, '')
    product_code = options[:product_code] || "PROD-#{Faker::Number.number(digits: 3)}"
    subject = options[:subject] || "Pedido de orçamento - Produto #{product_code}"
    
    <<~EML
      From: loja@fornecedorA.com
      To: vendas@suaempresa.com
      Subject: #{subject}
      Date: #{Time.current.rfc2822}
      
      Olá equipe,
      
      Gostaria de solicitar informações sobre o produto de código #{product_code}.
      
      Nome do cliente: #{name}
      E-mail: #{email}
      Telefone: #{format_phone(phone)}
      
      Atenciosamente,
      #{name}
    EML
  end
  
  # Gera email no formato Parceiro B
  def generate_parceiro_b_email(options = {})
    name = options[:name] || Faker::Name.name
    email = options[:email] || Faker::Internet.email
    phone = options[:phone] || Faker::PhoneNumber.cell_phone.gsub(/\D/, '')
    product_code = options[:product_code] || "PROD-#{Faker::Number.number(digits: 3)}"
    subject = options[:subject] || "Cliente interessado no #{product_code}"
    
    <<~EML
      From: contato@parceiroB.com
      To: vendas@suaempresa.com
      Subject: #{subject}
      Date: #{Time.current.rfc2822}
      
      Equipe,
      
      Segue solicitação recebida:
      
      Cliente: #{name}
      Email: #{email}
      Telefone: #{format_phone_international(phone)}
      Produto de interesse: #{product_code}
      
      Favor entrar em contato o quanto antes.
      
      Atenciosamente,
      Parceiro B
    EML
  end
  
  # Gera email inválido (sem parser)
  def generate_unknown_email(options = {})
    subject = options[:subject] || Faker::Lorem.sentence
    body = options[:body] || Faker::Lorem.paragraph
    
    <<~EML
      From: unknown@unknowndomain.com
      To: vendas@suaempresa.com
      Subject: #{subject}
      Date: #{Time.current.rfc2822}
      
      #{body}
    EML
  end
  
  # Gera email sem nome
  def generate_email_without_name(parser_type: :fornecedor_a)
    email = Faker::Internet.email
    phone = Faker::PhoneNumber.cell_phone.gsub(/\D/, '')
    
    if parser_type == :fornecedor_a
      <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Test
        Date: #{Time.current.rfc2822}
        
        E-mail: #{email}
        Telefone: #{format_phone(phone)}
      EML
    else
      <<~EML
        From: contato@parceiroB.com
        To: vendas@suaempresa.com
        Subject: Test
        Date: #{Time.current.rfc2822}
        
        Email: #{email}
        Telefone: #{phone}
      EML
    end
  end
  
  # Gera email sem contato (sem email e sem telefone)
  def generate_email_without_contact(parser_type: :fornecedor_a)
    name = Faker::Name.name
    
    if parser_type == :fornecedor_a
      <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Test
        Date: #{Time.current.rfc2822}
        
        Nome do cliente: #{name}
      EML
    else
      <<~EML
        From: contato@parceiroB.com
        To: vendas@suaempresa.com
        Subject: Test
        Date: #{Time.current.rfc2822}
        
        Cliente: #{name}
      EML
    end
  end
  
  private
  
  # Formata telefone brasileiro (11) 98888-7777
  def format_phone(phone)
    phone = phone.gsub(/\D/, '')
    return phone if phone.length < 10
    
    ddd = phone[0..1]
    if phone.length == 11
      "(#{ddd}) #{phone[2..6]}-#{phone[7..10]}"
    else
      "(#{ddd}) #{phone[2..5]}-#{phone[6..9]}"
    end
  end
  
  # Formata telefone internacional +55 31 97777-1111
  def format_phone_international(phone)
    phone = phone.gsub(/\D/, '')
    return phone if phone.length < 10
    
    "+55 #{phone[0..1]} #{phone[2..6]}-#{phone[7..10]}"
  end
end

RSpec.configure do |config|
  config.include EmailHelpers
end
