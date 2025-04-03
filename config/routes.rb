Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes
  namespace :api do
    # Auth routes
    post 'auth/register' => 'users#create'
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
        post 'generate_slots' => 'time_slots#generate_slots'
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
