Rails.application.routes.draw do
  devise_for :users
  root 'galaxies#index'
  resources :galaxies, only: [
    :index, :show, :new, :create, :destroy
  ] do
    resources :systems, only: [:show]
    resources :commanders, only: [:index, :new, :create] do
      member do
        patch :retire
      end
    end

    resources :ship_designs, only: [:index, :new, :create, :edit, :update]

    resources :fleets, only: [:index, :new, :create, :show, :edit, :update] do
      resources :ships, only: [:create, :update, :destroy], shallow: true
    end
    resource :advance_day, only: [:show, :create]
    resources :log_entries, only: [:index]
    resources :structures, only: [:index, :new, :create, :edit, :update] do
      member do
        post :start_upgrade
      end
    end
  end
  resources :users, only: [:show]
  resources :systems, only: [:edit, :update]
  resources :links, only: [:update]

end
