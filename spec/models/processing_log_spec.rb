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
  pending "add some examples to (or delete) #{__FILE__}"
end
