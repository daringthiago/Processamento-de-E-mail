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
class EmailFile < ApplicationRecord
  belongs_to :customer, optional: true
  belongs_to :processing_log
  
  validates :filename, presence: true
  validates :raw_content, presence: true
  
  after_create :enqueue_processing
  
  def reprocess!
    ProcessEmailJob.perform_later(id)
  end
  
  def parsed_mail
    @parsed_mail ||= Mail.read_from_string(raw_content)
  end
  
  private
  
  def enqueue_processing
    ProcessEmailJob.perform_later(id)
  end
end
