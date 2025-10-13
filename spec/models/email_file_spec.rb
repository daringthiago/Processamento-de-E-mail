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
require 'rails_helper'

RSpec.describe EmailFile, type: :model do
  describe 'associations' do
    it { should belong_to(:processing_log) }
    it { should belong_to(:customer).optional }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:filename) }
    it { should validate_presence_of(:raw_content) }
  end
  
  describe 'creation' do
    it 'creates email file with valid attributes' do
      email_file = create(:email_file)
      expect(email_file).to be_persisted
      expect(email_file.filename).to be_present
      expect(email_file.raw_content).to be_present
    end
    
    it 'can be created without customer' do
      email_file = create(:email_file, customer: nil)
      expect(email_file).to be_valid
    end
  end
  
  describe '#parsed_mail' do
    let(:email_file) { create(:email_file) }
    
    it 'returns a Mail object' do
      expect(email_file.parsed_mail).to be_a(Mail::Message)
    end
    
    it 'caches the parsed mail' do
      first_call = email_file.parsed_mail
      second_call = email_file.parsed_mail
      expect(first_call.object_id).to eq(second_call.object_id)
    end
  end
  
  describe 'callbacks' do
    it 'enqueues processing job after creation' do
      ActiveJob::Base.queue_adapter = :test
      
      expect {
        create(:email_file)
      }.to have_enqueued_job(ProcessEmailJob)
    end
  end

end
