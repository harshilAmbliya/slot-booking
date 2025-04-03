module Api
  class UsersController < BaseController
    include AdminAuthorization
    skip_before_action :authenticate_request!, only: [:create]
    before_action :set_user, only: [:show, :update, :destroy]
  
    # Override admin_required? to only require admin for index action
    def admin_required?
      action_name == 'index'
    end
  
    def index
      users = User.all
      render json: {
        message: "Users retrieved successfully",
        data: users.map { |user| user_response(user) }
      }
    end
  
    def show
      if @user == current_user || current_user&.admin?
        render json: {
          message: "User retrieved successfully",
          data: user_response(@user)
        }
      else
        render json: {
          message: "Unauthorized",
          errors: ["You are not authorized to view this user"]
        }, status: :unauthorized
      end
    end
  
    def create
      user = User.new(user_params)
      
      if user.save
        render json: {
          message: "User Registered successfully",
          data: user_response(user)
        }, status: :created
      else
        render json: {
          message: "Error Registering user",
          errors: user.errors.full_messages
        }, status: :unprocessable_entity
      end
    end
  
    def update
      if @user == current_user || current_user&.admin?
        if @user.update(user_params)
          render json: {
            message: "User updated successfully",
            data: user_response(@user)
          }
        else
          render json: {
            message: "Error updating user",
            errors: @user.errors.full_messages
          }, status: :unprocessable_entity
        end
      else
        render json: {
          message: "Unauthorized",
          errors: ["You are not authorized to update this user"]
        }, status: :unauthorized
      end
    end
  
    def destroy
      if @user == current_user || current_user&.admin?
        @user.destroy
        render json: {
          message: "User deleted successfully",
          data: nil
        }
      else
        render json: {
          message: "Unauthorized",
          errors: ["You are not authorized to delete this user"]
        }, status: :unauthorized
      end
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
      params.require(:user).permit(:name, :email, :password, :role)
    end

    def user_response(user)
      {
        id: user.id.to_s,
        name: user.name,
        email: user.email,
        role: user.role,
        created_at: user.created_at,
        updated_at: user.updated_at
      }
    end
  end
end 