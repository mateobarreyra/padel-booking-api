Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      namespace :auth do
        post :register
        post :login
        get :me
      end

      resources :canchas, only: [:index, :show, :create, :update, :destroy]
      resources :reservas, only: [:index, :show, :create]
    end
  end
end