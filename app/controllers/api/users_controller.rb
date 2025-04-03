module Api
  class UsersController < BaseController
    skip_before_action :authenticate_request!, only: [:create]
    before_action :set_user, only: [:show, :update, :destroy]
  
    def index
      users = User.all
      render json: {
        message: "Users retrieved successfully",
        data: users
      }
    end
  
    def show
      render json: {
        message: "User retrieved successfully",
        data: @user.as_json
      }
    end
  
    def create
      begin
        user = User.new(user_params)
        
        if user.save
          token = user.generate_jwt
          render json: {
            message: "User registered successfully",
            data: {
              token: token,
              user: user.as_json.merge(
                password_set: true,
                password_length: user_params[:password]&.length
              )
            }
          }, status: :created
        else
          render json: {
            message: "Error registering user",
            errors: user.errors.full_messages
          }, status: :unprocessable_entity
        end
      rescue => e
        Rails.logger.error("Registration error: #{e.message}")
        render json: {
          message: "Error during registration",
          errors: ["An unexpected error occurred"]
        }, status: :internal_server_error
      end
    end
  
    def update
      if @user.update(user_params)
        render json: {
          message: "User updated successfully",
          data: @user.as_json
        }
      else
        render json: {
          message: "Error updating user",
          errors: @user.errors.full_messages
        }, status: :unprocessable_entity
      end
    end
  
    def destroy
      @user.destroy
      render json: {
        message: "User deleted successfully",
        data: nil
      }
    end
  
    private
  
    def set_user
      @user = User.find(params[:id])
    rescue Mongoid::Errors::DocumentNotFound
      render json: {
        message: "Error",
        errors: ["User not found"]
      }, status: :not_found
    end
  
    def user_params
      params.require(:user).permit(:name, :email, :password, :password_confirmation)
    end
  end
end 