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
FactoryBot.define do
  factory :customer do
    name { Faker::Name.name }
    email { Faker::Internet.email }
    phone { Faker::PhoneNumber.cell_phone }
    product_code { "PROD-#{Faker::Number.number(digits: 3)}" }
    subject { Faker::Lorem.sentence }
  end
end
