module Api
  class AuthController < BaseController
    skip_before_action :authenticate_request!, only: [:login]

    def login
      user = User.find_by(email: params[:email].downcase)

      if user&.authenticate(params[:password])
        token = user.generate_jwt
        render json: {
          message: "Login successful",
          data: {
            token: token,
            user: user.as_json
          }
        }
      else
        render json: {
          message: "Invalid email or password",
          errors: ["Invalid credentials"]
        }, status: :unauthorized
      end
    rescue => e
      Rails.logger.error("Login error: #{e.message}")
      render json: {
        message: "Error during login",
        errors: ["An unexpected error occurred"]
      }, status: :internal_server_error
    end
  end
end 