namespace :parsers do
  desc "Testa parsers com emails de exemplo"
  task test: :environment do
    emails_dir = Rails.root.join('spec', 'fixtures', 'emails')
    
    FileUtils.mkdir_p(emails_dir)
    
    Dir.glob(emails_dir.join('*.eml')).each do |file_path|
      filename = File.basename(file_path)
      content = File.read(file_path)
      
      puts "\n" + "="*60
      puts "Testando: #{filename}"
      puts "="*60
      
      log = ProcessingLog.create!(
        filename: filename,
        status: 'pending'
      )
      
      email_file = EmailFile.create!(
        filename: filename,
        raw_content: content,
        processing_log: log
      )
      
      processor = Services::EmailProcessor.new(email_file)
      result = processor.process
      
      if result[:success]
        puts "SUCESSO"
        puts "Parser usado: #{result[:parser_used]}"
        puts "Dados extraídos:"
        result[:data].each do |key, value|
          puts "  #{key}: #{value}"
        end
      else
        puts "FALHA"
        puts "Erro: #{result[:error_message]}"
      end
    end
    
    puts "\n" + "="*60
    puts "Estatísticas:"
    puts "Total processados: #{ProcessingLog.count}"
    puts "Sucessos: #{ProcessingLog.successful.count}"
    puts "Falhas: #{ProcessingLog.failed.count}"
    puts "="*60
  end
end
