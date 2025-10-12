class EmailFilesController < ApplicationController
  def index
    @email_files = EmailFile.includes(:processing_log, :customer)
                            .order(created_at: :desc)
                            .page(params[:page])
                            .per(20)
  end
  
  def new
    @email_file = EmailFile.new
  end
  
  def create
    uploaded_file = params[:email_file][:file]
    
    if uploaded_file.blank?
      @email_file = EmailFile.new
      render :new, status: :unprocessable_entity and return
    end
    
    unless valid_file_extension?(uploaded_file.original_filename)
      @email_file = EmailFile.new
      render :new, status: :unprocessable_entity and return
    end
    
    unless valid_mime_type?(uploaded_file.content_type)
      @email_file = EmailFile.new
      render :new, status: :unprocessable_entity and return
    end

    processing_log = ProcessingLog.create!(
      filename: uploaded_file.original_filename,
      status: 'pending'
    )
    
    @email_file = EmailFile.new(
      filename: uploaded_file.original_filename,
      raw_content: uploaded_file.read,
      processing_log: processing_log
    )
    
    if @email_file.save
      flash[:success] = "Arquivo enviado com sucesso! Processamento iniciado."
      redirect_to email_file_path(@email_file)
    else
      flash.now[:alert] = "Erro ao enviar arquivo: #{@email_file.errors.full_messages.join(', ')}"
      render :new, status: :unprocessable_entity
    end
  end
  
  def show
    @email_file = EmailFile.includes(:processing_log, :customer).find(params[:id])
    @processing_log = @email_file.processing_log
  end
  
  def reprocess
    @email_file = EmailFile.find(params[:id])
    @email_file.reprocess!
    
    flash[:success] = "Email reenviado para processamento!"
    redirect_to email_file_path(@email_file)
  end
  
  private
  
  def valid_file_extension?(filename)
    File.extname(filename).downcase == '.eml'
  end
  
  def valid_mime_type?(content_type)
    valid_types = [
      'message/rfc822',
      'text/plain',
      'application/octet-stream'
    ]
    
    valid_types.include?(content_type)
  end
end
