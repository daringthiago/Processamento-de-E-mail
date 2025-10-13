require 'rails_helper'

RSpec.describe Services::EmailProcessor do
  let(:processing_log) { create(:processing_log, status: 'pending') }
  
  describe '#process with FornecedorA email' do
    let(:customer_name) { 'Teste Teste' }
    let(:customer_email) { 'teste@example.com' }
    
    let(:mail_content) do
      <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Pedido - PROD123
        Date: #{Time.current.rfc2822}
        
        Nome do cliente: #{customer_name}
        E-mail: #{customer_email}
        Telefone: (11) 98888-7777
      EML
    end
    
    let(:email_file) { create(:email_file, processing_log: processing_log, raw_content: mail_content) }
    let(:processor) { described_class.new(email_file) }
    
    before do
      allow_any_instance_of(EmailFile).to receive(:enqueue_processing)
    end
    
    it 'processes successfully' do
      result = processor.process
      
      expect(result[:success]).to be true
      expect(result[:data]).to be_a(Hash)
      expect(result[:data][:name]).to eq(customer_name)
      expect(result[:data][:email]).to eq(customer_email.downcase)
    end
    
    it 'uses correct parser' do
      result = processor.process
      expect(result[:parser_used]).to eq('Parsers::SupplierAParser')
    end
    
    it 'updates sender in processing_log' do
      processor.process
      expect(processing_log.reload.sender).to eq('fornecedorA.com')
    end
  end
  
  describe '#process with ParceiroDB email' do
    let(:mail_content) do
      <<~EML
        From: contato@parceiroB.com
        To: vendas@suaempresa.com
        Subject: Cliente interessado
        Date: #{Time.current.rfc2822}
        
        Cliente: Maria Santos
        Email: maria@example.com
        Telefone: +55 11 99999-8888
        Produto de interesse: PROD-456
      EML
    end
    
    let(:email_file) { create(:email_file, processing_log: processing_log, raw_content: mail_content) }
    let(:processor) { described_class.new(email_file) }
    
    before do
      allow_any_instance_of(EmailFile).to receive(:enqueue_processing)
    end
    
    it 'processes successfully' do
      result = processor.process
      expect(result[:success]).to be true
    end
  end
  
  describe '#process with unsupported email format' do
    let(:mail_content) do
      <<~EML
        From: unknown@unknowndomain.com
        To: vendas@suaempresa.com
        Subject: Random email
        Date: #{Time.current.rfc2822}
        
        This email has no proper format
      EML
    end
    
    let(:email_file) { create(:email_file, processing_log: processing_log, raw_content: mail_content) }
    let(:processor) { described_class.new(email_file) }
    
    before do
      allow_any_instance_of(EmailFile).to receive(:enqueue_processing)
    end
    
    it 'fails gracefully' do
      result = processor.process
      
      expect(result[:success]).to be false
      expect(result[:error]).to be_present
      expect(result[:error_message]).to be_present
    end
  end
end
