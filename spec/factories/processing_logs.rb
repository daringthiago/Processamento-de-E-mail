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
    filename { "email_#{Faker::Number.number(digits: 3)}.eml" }
    status { 'pending' }
    sender { nil }
    extracted_data { {} }
    error_message { nil }
    processed_at { nil }
    
    trait :successful do
      status { 'success' }
      sender { 'fornecedorA.com' }
      extracted_data do
        {
          name: Faker::Name.name,
          email: Faker::Internet.email,
          phone: Faker::PhoneNumber.cell_phone,
          product_code: "PROD-123"
        }
      end
      processed_at { Time.current }
    end
    
    trait :failed do
      status { 'failed' }
      error_message { 'Parser not found' }
      processed_at { Time.current }
    end
    
    trait :pending do
      status { 'pending' }
    end
  end
end
