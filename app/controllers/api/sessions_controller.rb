module Api
  class SessionsController < BaseController
    skip_before_action :authenticate_request, only: [:create]

    def create
      user = User.find_by(email: params[:email])
      
      if user&.authenticate(params[:password])
        token = JwtService.encode({ user_id: user.id })
        render json: {
          message: "Login successful",
          data: {
            id: user.id,
            name: user.name,
            email: user.email,
            token: token
          }
        }, status: :ok
      else
        render json: {
          message: "Invalid email or password",
          data: nil
        }, status: :unauthorized
      end
    end

    def destroy
      render json: {
        message: "Logout successful",
        data: nil
      }, status: :ok
    end
  end
end 