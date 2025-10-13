module ApplicationHelper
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
