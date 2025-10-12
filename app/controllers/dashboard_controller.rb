class DashboardController < ApplicationController
  def index
    @total_emails = EmailFile.count
    @total_customers = Customer.count
    @total_logs = ProcessingLog.count
    
    @success_count = ProcessingLog.successful.count
    @failed_count = ProcessingLog.failed.count
    @pending_count = ProcessingLog.pending.count
    
    @success_rate = @total_logs > 0 ? ((@success_count.to_f / @total_logs) * 100).round(2) : 0
    
    @recent_logs = ProcessingLog.recent.limit(10)
    @recent_customers = Customer.order(created_at: :desc).limit(5)
  end
end
