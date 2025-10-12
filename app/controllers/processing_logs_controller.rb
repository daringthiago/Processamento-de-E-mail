class ProcessingLogsController < ApplicationController
  def index
    @logs = ProcessingLog.includes(:email_file)
                        .order(created_at: :desc)
                        .page(params[:page])
                        .per(20)
    
    if params[:status].present?
      @logs = @logs.where(status: params[:status])
    end
    
    if params[:sender].present?
      @logs = @logs.where(sender: params[:sender])
    end
  end
  
  def show
    @log = ProcessingLog.includes(:email_file).find(params[:id])
  end
end
