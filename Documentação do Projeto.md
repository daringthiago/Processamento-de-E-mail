# Model Customer -- Salvar dados do customer
docker-compose run --rm web rails generate model Customer \
  name:string \
  email:string \
  phone:string \
  product_code:string \
  subject:string

# Model ProcessingLog - Salvar dados do processamento dos arquivos
docker-compose run --rm web rails generate model ProcessingLog \
  filename:string \
  status:string \
  sender:string \
  extracted_data:jsonb \
  error_message:text \
  processed_at:datetime

# Model EmailFile - Salvar arquivos
docker-compose run --rm web rails generate model EmailFile \
  filename:string \
  raw_content:text \
  customer:references \
  processing_log:references
