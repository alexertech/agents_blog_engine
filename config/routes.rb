Rails.application.routes.draw do
  root "posts#index"

  resource :session, only: %i[new create destroy]
  resources :passwords, param: :token

  resources :posts, only: %i[index show], param: :slug do
    resources :comments, only: :create
  end

  namespace :admin do
    resources :posts, except: :show
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
