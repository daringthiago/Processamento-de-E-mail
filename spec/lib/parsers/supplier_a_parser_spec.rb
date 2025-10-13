require 'rails_helper'

RSpec.describe Parsers::SupplierAParser do
  describe '.can_parse?' do
    it 'returns true for fornecedorA.com emails' do
      mail_content = generate_fornecedor_a_email
      mail = Mail.read_from_string(mail_content)
      
      expect(described_class.can_parse?(mail)).to be true
    end
    
    it 'returns false for other domains' do
      mail_content = generate_parceiro_b_email
      mail = Mail.read_from_string(mail_content)
      
      expect(described_class.can_parse?(mail)).to be false
    end
  end
  
  describe '#parse' do
    let(:customer_name) { Faker::Name.name }
    let(:customer_email) { Faker::Internet.email }
    let(:customer_phone) { '11987654321' }
    let(:product_code) { 'ABC123' }
    
    let(:mail_content) do
      generate_fornecedor_a_email(
        name: customer_name,
        email: customer_email,
        phone: customer_phone,
        product_code: product_code
      )
    end
    
    let(:mail) { Mail.read_from_string(mail_content) }
    let(:parser) { described_class.new(mail) }
    let(:result) { parser.parse }
    
    it 'extracts name correctly' do
      expect(result[:name]).to eq(customer_name)
    end
    
    it 'extracts email correctly' do
      expect(result[:email]).to eq(customer_email.downcase)
    end
    
    it 'extracts phone correctly' do
      expect(result[:phone]).to eq(customer_phone)
    end
    
    it 'extracts product code correctly' do
      expect(result[:product_code]).to eq(product_code)
    end
    
    it 'includes subject' do
      expect(result[:subject]).to include(product_code)
    end
    
    it 'returns all required fields' do
      expect(result).to have_key(:name)
      expect(result).to have_key(:email)
      expect(result).to have_key(:phone)
      expect(result).to have_key(:product_code)
      expect(result).to have_key(:subject)
    end
  end
  
  describe 'validation' do
    it 'requires name' do
      mail_content = <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Test
        Date: #{Time.current.rfc2822}
        
        E-mail: test@example.com
        Telefone: (11) 98888-7777
      EML
      
      mail = Mail.read_from_string(mail_content)
      parser = described_class.new(mail)
      
      expect { parser.parse }.to raise_error(ArgumentError, /Nome em branco!/)
    end
    
    it 'requires email' do
      mail_content = <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Test
        Date: #{Time.current.rfc2822}
        
        Nome do cliente: Test User
        Telefone: (11) 98888-7777
      EML
      
      mail = Mail.read_from_string(mail_content)
      parser = described_class.new(mail)
      
      expect { parser.parse }.to raise_error(ArgumentError, /E-mail em branco!/)
    end
    
    it 'requires phone' do
      mail_content = <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Test
        Date: #{Time.current.rfc2822}
        
        Nome do cliente: Test User
        E-mail: test@example.com
      EML
      
      mail = Mail.read_from_string(mail_content)
      parser = described_class.new(mail)
      
      expect { parser.parse }.to raise_error(ArgumentError, /Telefone em branco!/)
    end
  end


  
  describe 'edge cases' do
    it 'handles emails with only phone (no email)' do
      mail_content = generate_fornecedor_a_email(email: nil)
      mail = Mail.read_from_string(mail_content)
      parser = described_class.new(mail)
      
      result = parser.parse
      expect(result[:phone]).to be_present
    end
    
    it 'handles emails with only email (no phone)' do
      mail_content = generate_fornecedor_a_email(phone: nil)
      mail = Mail.read_from_string(mail_content)
      parser = described_class.new(mail)
      
      result = parser.parse
      expect(result[:email]).to be_present
    end
  end
end
