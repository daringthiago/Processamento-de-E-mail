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
      render :new, status: :unprocessable_entity
      return
    end
    
    processing_log = ProcessingLog.create(
      filename: uploaded_file.original_filename,
      status: 'pending'
    )
    
    @email_file = EmailFile.new(
      uploaded_file: uploaded_file,
      processing_log: processing_log
    )
    
    if @email_file.save
      flash[:success] = "Arquivo enviado com sucesso! Processamento iniciado."
      redirect_to email_file_path(@email_file)
    else
      flash.now[:alert] = @email_file.errors.full_messages.to_sentence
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
end
