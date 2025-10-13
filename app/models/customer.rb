# == Schema Information
#
# Table name: customers
#
#  id           :bigint           not null, primary key
#  email        :string
#  name         :string           not null
#  phone        :string
#  product_code :string
#  subject      :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_customers_on_created_at  (created_at)
#  index_customers_on_email       (email)
#
class Customer < ApplicationRecord
  has_many :email_files, dependent: :nullify
  
  validates :name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }

  scope :recent, -> { order(created_at: :desc) }
end
