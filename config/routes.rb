Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      resources :quotes, only: [:create]
      resources :shipments, only: %i[index create]
      post "webhooks/tracking", to: "webhooks#tracking"
    end
  end
end