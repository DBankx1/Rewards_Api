# config/routes.rb
Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # Auth (Devise)
      devise_for :users,
        path: "auth",
        path_names: { sign_in: "sign_in", sign_out: "sign_out", registration: "register" },
        controllers: {
          sessions: "api/v1/auth/sessions",
          registrations: "api/v1/auth/registrations"
        },
        defaults: { format: :json }

      resource :profile, only: [ :show ], controller: "users/profiles"

      resources :rewards, only: [ :index, :show ]

      resources :categories, only: [ :index, :show ]

      resources :redemptions, only: [ :index, :create, :show ]
    end
  end

  # Health check
  get "up", to: proc { [ 200, {}, [ "OK" ] ] }
end
