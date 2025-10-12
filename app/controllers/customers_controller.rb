class CustomersController < ApplicationController
  def index
    @customers = Customer.includes(:email_files)
                        .order(created_at: :desc)
                        .page(params[:page])
                        .per(20)
    
    if params[:search].present?
      @customers = @customers.where("name ILIKE ? OR email ILIKE ?", 
                                    "%#{params[:search]}%", 
                                    "%#{params[:search]}%")
    end
  end
  
  def show
    @customer = Customer.includes(email_files: :processing_log).find(params[:id])
  end
end
