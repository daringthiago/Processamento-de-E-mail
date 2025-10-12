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
class ProcessingLog < ApplicationRecord
  has_one :email_file, dependent: :nullify
  
  validates :filename, presence: true
  validates :status, presence: true, inclusion: { in: %w[pending success failed] }
  
  scope :successful, -> { where(status: 'success') }
  scope :failed, -> { where(status: 'failed') }
  scope :pending, -> { where(status: 'pending') }
  scope :recent, -> { order(created_at: :desc) }
  
  def success?
    status == 'success'
  end
  
  def failed?
    status == 'failed'
  end

  def pending?
    status == 'pending'
  end
  
  def mark_as_success!(data)
    update!(
      status: 'success',
      extracted_data: data,
      processed_at: Time.current
    )
  end
  
  def mark_as_failed!(error)
    update!(
      status: 'failed',
      error_message: error.is_a?(Exception) ? error.message : error.to_s,
      processed_at: Time.current
    )
  end
end
