module AdminAuthorization
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_admin!, if: :admin_required?
  end

  private

  def authenticate_admin!
    unless current_user&.admin?
      render json: {
        message: "Unauthorized",
        errors: ["You don't have permission to access this resource"]
      }, status: :forbidden
    end
  end

  def admin_required?
    true # Override this in controllers that need conditional admin authorization
  end
end 