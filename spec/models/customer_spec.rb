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
require 'rails_helper'

RSpec.describe Customer, type: :model do
  describe 'associations' do
    it { should have_many(:email_files).dependent(:nullify) }
  end
  
  describe 'validations' do
    it { should validate_presence_of(:name) }
    
    context 'email format' do
      it 'accepts valid email' do
        customer = build(:customer, email: 'valid@example.com')
        expect(customer).to be_valid
      end
      
      it 'rejects invalid email' do
        customer = build(:customer, email: 'invalid-email')
        expect(customer).not_to be_valid
      end
      
      it 'allows blank email' do
        customer = build(:customer, email: nil)
        expect(customer).to be_valid
      end
    end
  end
  
  describe 'creation' do
    it 'creates a customer with valid attributes' do
      customer = create(:customer)
      expect(customer).to be_persisted
      expect(customer.name).to be_present
    end
    
    it 'requires name' do
      customer = build(:customer, name: nil)
      expect(customer).not_to be_valid
      expect(customer.errors[:name]).to include("can't be blank")
    end
  end
  
  describe 'scopes' do
    let!(:old_customer) { create(:customer, created_at: 2.days.ago) }
    let!(:new_customer) { create(:customer, created_at: 1.hour.ago) }
    
    it 'orders by most recent' do
      expect(Customer.recent.first).to eq(new_customer)
    end
  end
end
