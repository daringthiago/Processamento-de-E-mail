require 'rails_helper'

RSpec.describe Parsers::BaseEmailParser do
  let(:mail_content) do
    <<~EML
      From: test@example.com
      To: system@example.com
      Subject: Test Email
      
      Test body
    EML
  end
  
  let(:mail) { Mail.read_from_string(mail_content) }
  
  describe '.can_parse?' do
    it 'raises NotImplementedError' do
      expect {
        described_class.can_parse?(mail)
      }.to raise_error(NotImplementedError)
    end
  end
  
  describe '#parse' do
    let(:parser) { described_class.new(mail) }
    
    it 'raises NotImplementedError for extract methods' do
      expect { parser.parse }.to raise_error(NotImplementedError)
    end
  end
end
