namespace :cache do
  desc "Limpar cache do dashboard"
  task clear_dashboard: :environment do
    Rails.cache.delete('dashboard_stats')
    puts "Cache do dashboard limpo"
  end
  
  desc "Limpar todo o cache"
  task clear: :environment do
    Rails.cache.clear
    puts "Todo o cache foi limpo"
  end
  
  desc "Mostrar informações do cache"
  task info: :environment do
    puts "Informações do Cache:"
    puts "Store: #{Rails.cache.class.name}"
    puts "Namespace: #{Rails.application.config.cache_store[1][:namespace] rescue 'N/A'}"
    
    if Rails.cache.respond_to?(:redis)
      puts "Redis: Conectado"
      puts "Keys: #{Rails.cache.redis.keys('*').count}"
    end
  end
end
