class DashboardController < ApplicationController
  def index
    # Cache com atualização de 1 hora
    @stats = Rails.cache.fetch('dashboard_stats', expires_in: 1.hour) do
      {
        total_emails: EmailFile.count,
        total_customers: Customer.count,
        total_logs: ProcessingLog.count,
        success_count: ProcessingLog.successful.count,
        failed_count: ProcessingLog.failed.count,
        pending_count: ProcessingLog.pending.count
      }
    end
    
    # Calcular taxa de sucesso
    @success_rate = if @stats[:total_logs].positive?
      ((@stats[:success_count].to_f / @stats[:total_logs]) * 100).round(2)
    else
      0
    end
    
    # Cache de logs recentes
    @recent_logs = Rails.cache.fetch(
      ['dashboard_recent_logs', ProcessingLog.maximum(:updated_at)],
      expires_in: 1.hour
    ) do
      ProcessingLog.recent.limit(10).to_a
    end
    
    # Cache de clientes recentes
    @recent_customers = Rails.cache.fetch(
      ['dashboard_recent_customers', Customer.maximum(:updated_at)],
      expires_in: 1.hour
    ) do
      Customer.order(created_at: :desc).limit(5).to_a
    end
  end
end
