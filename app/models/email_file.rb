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
  
  attr_accessor :uploaded_file
  
  validates :filename, presence: true
  validates :raw_content, presence: true
  
  validate :validate_file_extension, if: -> { uploaded_file.present? }
  validate :validate_file_mime_type, if: -> { uploaded_file.present? }
  
  before_validation :set_file_attributes, if: -> { uploaded_file.present? }
  after_create :enqueue_processing
  after_create :clear_dashboard_cache
  after_update :clear_dashboard_cache
  after_destroy :clear_dashboard_cache
  
  def parsed_mail
    @parsed_mail ||= Mail.read_from_string(raw_content)
  end
  
  def reprocess!
    processing_log.update(status: 'pending', processed_at: nil)
    ProcessEmailJob.perform_later(id)
  end
  
  private
  
  # Define filename e raw_content a partir do uploaded_file
  def set_file_attributes
    self.filename = uploaded_file.original_filename
    self.raw_content = uploaded_file.read
  end
  
  def validate_file_extension
    extension = File.extname(uploaded_file.original_filename).downcase
    
    unless extension == '.eml'
      errors.add(:uploaded_file, "deve ser um arquivo .eml (enviado: #{extension})")
    end
  end
  
  # Valida tipo MIME do arquivo
  def validate_file_mime_type
    valid_types = [
      'message/rfc822',
      'text/plain',
      'application/octet-stream'
    ]
    
    unless valid_types.include?(uploaded_file.content_type)
      errors.add(:uploaded_file, "tipo inválido (recebido: #{uploaded_file.content_type})")
    end
  end
  
  def enqueue_processing
    ProcessEmailJob.perform_later(id)
  end
  
  def clear_dashboard_cache
    Rails.cache.delete('dashboard_stats')
  end
end
