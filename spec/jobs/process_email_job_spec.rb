require 'rails_helper'

RSpec.describe ProcessEmailJob, type: :job do
  include ActiveJob::TestHelper
  
  describe '#perform' do
    let(:processing_log) { create(:processing_log, status: 'pending') }
    
    before do
      ActiveJob::Base.queue_adapter = :test
      allow_any_instance_of(EmailFile).to receive(:enqueue_processing)
    end
    
    context 'with valid fornecedor A email' do
      let(:mail_content) { generate_fornecedor_a_email }
      let(:email_file) do
        create(:email_file,
               processing_log: processing_log,
               raw_content: mail_content)
      end
      
      it 'processes email successfully' do
        described_class.perform_now(email_file.id)
        
        processing_log.reload
        expect(processing_log.status).to eq('success')
      end
      
      it 'creates customer with extracted data' do
        expect {
          described_class.perform_now(email_file.id)
        }.to change(Customer, :count).by(1)
        
        customer = Customer.last
        expect(customer.name).to be_present
        expect(customer.email).to be_present
      end
    end
    
    context 'with unknown email format' do
      let(:mail_content) { generate_unknown_email }
      let(:email_file) do
        create(:email_file,
               processing_log: processing_log,
               raw_content: mail_content)
      end
      
      it 'handles errors gracefully' do
        described_class.perform_now(email_file.id)
        
        processing_log.reload
        expect(processing_log.status).to eq('failed')
        expect(processing_log.error_message).to be_present
      end
    end
  end
end
