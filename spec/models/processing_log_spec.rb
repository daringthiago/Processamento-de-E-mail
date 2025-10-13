# == Schema Information
#
# Table name: processing_logs
#
#  id             :bigint           not null, primary key
#  error_message  :text
#  extracted_data :jsonb
#  filename       :string           not null
#  processed_at   :datetime
#  sender         :string
#  status         :string           default("pending"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  index_processing_logs_on_created_at    (created_at)
#  index_processing_logs_on_processed_at  (processed_at)
#  index_processing_logs_on_sender        (sender)
#  index_processing_logs_on_status        (status)
#
require 'rails_helper'

RSpec.describe ProcessingLog, type: :model do
  describe 'associations' do
    it { should have_one(:email_file).dependent(:nullify) }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:filename) }
    it { should validate_presence_of(:status) }
    it { should validate_inclusion_of(:status).in_array(%w[pending success failed]) }
  end
  
  describe 'scopes' do
    let!(:successful_log) { create(:processing_log, :successful) }
    let!(:failed_log) { create(:processing_log, :failed) }
    let!(:pending_log) { create(:processing_log, :pending) }
    
    it 'filters successful logs' do
      expect(ProcessingLog.successful).to include(successful_log)
      expect(ProcessingLog.successful).not_to include(failed_log, pending_log)
    end
    
    it 'filters failed logs' do
      expect(ProcessingLog.failed).to include(failed_log)
      expect(ProcessingLog.failed).not_to include(successful_log, pending_log)
    end
    
    it 'filters pending logs' do
      expect(ProcessingLog.pending).to include(pending_log)
      expect(ProcessingLog.pending).not_to include(successful_log, failed_log)
    end
    
    it 'orders by most recent' do
      expect(ProcessingLog.recent.first).to eq(pending_log)
    end
  end
  
  describe 'status methods' do
    it 'identifies successful status' do
      log = create(:processing_log, :successful)
      expect(log.success?).to be true
      expect(log.failed?).to be false
    end
    
    it 'identifies failed status' do
      log = create(:processing_log, :failed)
      expect(log.failed?).to be true
      expect(log.success?).to be false
    end
  end
  
  describe '#mark_as_success!' do
    let(:log) { create(:processing_log, :pending) }
    let(:data) { { name: 'João', email: 'joao@example.com' } }
    
    it 'updates status to success' do
      log.mark_as_success!(data)
      expect(log.reload.status).to eq('success')
      expect(log.extracted_data).to eq(data.stringify_keys)
      expect(log.processed_at).to be_present
    end
  end
  
  describe '#mark_as_failed!' do
    let(:log) { create(:processing_log, :pending) }
    let(:error) { StandardError.new('Test error') }
    
    it 'updates status to failed' do
      log.mark_as_failed!(error)
      expect(log.reload.status).to eq('failed')
      expect(log.error_message).to eq('Test error')
      expect(log.processed_at).to be_present
    end
  end
end
