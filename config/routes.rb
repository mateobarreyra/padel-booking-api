Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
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
    end
  end
end