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
FactoryBot.define do
  factory :processing_log do
    filename { "MyString" }
    status { "MyString" }
    sender { "MyString" }
    extracted_data { "" }
    error_message { "MyText" }
    processed_at { "2025-10-12 06:48:14" }
  end
end
