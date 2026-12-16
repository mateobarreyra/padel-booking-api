Rails.application.routes.draw do
  get "/health", to: "system#health"
  get "/metrics", to: "system#metrics"

  namespace :api do
    namespace :v1 do
      get :docs, to: "docs#openapi"

      namespace :auth do
        post :register
        post :login
        get :me
      end

      resources :canchas, only: [:index, :show, :create, :update, :destroy] do
        member do
          get :disponibilidad
        end
      end

      resources :reservas, only: [:index, :show, :create] do
        member do
          patch :confirmar
          patch :cancelar
        end
      end

      namespace :reportes do
        get :facturacion
      end
    end
  end
end