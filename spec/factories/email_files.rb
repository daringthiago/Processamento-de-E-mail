# == Schema Information
#
# Table name: email_files
#
#  id                :bigint           not null, primary key
#  filename          :string           not null
#  raw_content       :text             not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  customer_id       :bigint
#  processing_log_id :bigint           not null
#
# Indexes
#
#  index_email_files_on_customer_id        (customer_id)
#  index_email_files_on_filename           (filename)
#  index_email_files_on_processing_log_id  (processing_log_id)
#
# Foreign Keys
#
#  fk_rails_...  (customer_id => customers.id)
#  fk_rails_...  (processing_log_id => processing_logs.id)
#
FactoryBot.define do
  factory :email_file do
    filename { "email_#{Faker::Number.number(digits: 4)}.eml" }
    
    # Gerar email inline sem usar helper
    raw_content do
      <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Pedido de orçamento - Produto PROD#{Faker::Number.number(digits: 3)}
        Date: #{Time.current.rfc2822}
        
        Olá equipe,
        
        Nome do cliente: #{Faker::Name.name}
        E-mail: #{Faker::Internet.email}
        Telefone: (#{Faker::Number.leading_zero_number(digits: 2)}) #{Faker::Number.number(digits: 5)}-#{Faker::Number.number(digits: 4)}
        
        Atenciosamente
      EML
    end
    
    association :processing_log
    customer { nil }
    
    trait :with_customer do
      association :customer
    end
    
    trait :fornecedor_a do
      raw_content do
        <<~EML
          From: loja@fornecedorA.com
          To: vendas@suaempresa.com
          Subject: Pedido - PROD#{Faker::Number.number(digits: 3)}
          Date: #{Time.current.rfc2822}
          
          Nome do cliente: #{Faker::Name.name}
          E-mail: #{Faker::Internet.email}
          Telefone: (11) #{Faker::Number.number(digits: 5)}-#{Faker::Number.number(digits: 4)}
        EML
      end
    end
    
    trait :parceiro_b do
      raw_content do
        <<~EML
          From: contato@parceiroB.com
          To: vendas@suaempresa.com
          Subject: Cliente interessado
          Date: #{Time.current.rfc2822}
          
          Cliente: #{Faker::Name.name}
          Email: #{Faker::Internet.email}
          Telefone: +55 11 #{Faker::Number.number(digits: 5)}-#{Faker::Number.number(digits: 4)}
          Produto de interesse: PROD-#{Faker::Number.number(digits: 3)}
        EML
      end
    end
    
    trait :unknown_format do
      raw_content do
        <<~EML
          From: unknown@unknowndomain.com
          To: vendas@suaempresa.com
          Subject: #{Faker::Lorem.sentence}
          Date: #{Time.current.rfc2822}
          
          #{Faker::Lorem.paragraph}
        EML
      end
    end
  end
end
