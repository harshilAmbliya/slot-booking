module JwtAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request!
    
    attr_reader :current_user
  end

  private

  def authenticate_request!
    return invalid_authentication if !auth_token

    begin
      jwt_payload = JWT.decode(auth_token, JWT_CONFIG.secret_key, true, algorithm: 'HS256').first
      @current_user = User.find(jwt_payload['user_id'])
    rescue JWT::ExpiredSignature
      return render json: {
        message: 'Auth token has expired',
        errors: ['Token has expired']
      }, status: :unauthorized
    rescue JWT::DecodeError
      return render json: {
        message: 'Invalid auth token',
        errors: ['Invalid token']
      }, status: :unauthorized
    rescue Mongoid::Errors::DocumentNotFound
      return render json: {
        message: 'Invalid user',
        errors: ['User not found']
      }, status: :unauthorized
    end
  end

  def auth_token
    @auth_token ||= request.headers['Authorization']&.split(' ')&.last
  end

  def invalid_authentication
    render json: {
      message: 'Authentication required',
      errors: ['Please provide valid credentials']
    }, status: :unauthorized
  end
end 