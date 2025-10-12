class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  
  # Adicionar helper methods se necessário
  helper_method :status_badge_class
  
  private
  
  def status_badge_class(status)
    case status
    when 'success'
      'badge bg-success'
    when 'failed'
      'badge bg-danger'
    when 'pending'
      'badge bg-warning'
    else
      'badge bg-secondary'
    end
  end
end
