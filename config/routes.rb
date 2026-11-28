Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"

  namespace :v1, defaults: { format: :json } do
    resources :users, only: [ :show, :create ]
    resources :sessions, only: [ :index, :create, :destroy ] do
      collection do
        delete :current, action: :destroy_current
        delete :others, action: :destroy_others
      end
    end

    resource :me, only: [ :show, :update ], controller: "me"
  end
end
