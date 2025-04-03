Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"

  # Root route (dashboard or home page)
  # root "dashboard#index"

  # # Authentication routes
  # get "login" => "sessions#new", as: :login
  # post "login" => "sessions#create"
  # delete "logout" => "sessions#destroy", as: :logout
  # get "signup" => "registrations#new", as: :signup
  # post "signup" => "registrations#create"

  # # User management
  # resources :users do
  #   member do
  #     put :activate                    # Activate user account
  #     put :deactivate                  # Deactivate user account
  #     get :profile                     # User profile
  #     patch :update_profile            # Update profile
  #   end
    
  #   collection do
  #     get :search                      # Search users
  #     post :bulk_create                # Bulk create users
  #     delete :bulk_delete              # Bulk delete users
  #   end

  #   # Nested resources
  #   resources :time_slots, shallow: true do
  #     member do
  #       post :book
  #       post :cancel
  #       post :reschedule
  #     end

  #     collection do
  #       get :available                 # Get available time slots
  #       get :booked                    # Get booked time slots
  #     end
  #   end
  # end

  # # Admin namespace
  # namespace :admin do
  #   get "dashboard" => "dashboard#index", as: :dashboard
  #   resources :users do
  #     collection do
  #       get :inactive                  # List inactive users
  #       get :blocked                   # List blocked users
  #     end
  #   end
  #   resources :time_slots
  #   resources :settings
  # end

  # API routes
  namespace :api do
    # Auth routes
    post 'auth/register' => 'auth#register'
    post 'auth/login' => 'auth#login'

    # User routes
    get 'users' => 'users#index'
    post 'users' => 'users#create'
    get 'users/:id' => 'users#show'
    put 'users/:id' => 'users#update'
    delete 'users/:id' => 'users#destroy'

    # Time slots routes
    resources :time_slots, only: [:index, :create] do
      collection do
        get 'available' => 'time_slots#available'
      end
      member do
        post 'book' => 'bookings#create'
      end
    end

    # Bookings routes
    resources :bookings, only: [:index, :show, :destroy] do
      member do
        delete 'cancel' => 'bookings#cancel'
      end
    end

    # User bookings
    get 'users/:user_id/bookings' => 'bookings#user_bookings'
  end

  # Health check endpoint for monitoring
  get "health" => "health#show"

  # Catch-all route for handling 404s
  match "*path", to: "errors#not_found", via: :all
end
