Rails.application.routes.draw do
  devise_for :users
  root 'galaxies#index'
  resources :galaxies, only: [
    :index, :show, :new, :create, :destroy
  ] do
    resources :systems, only: [:show,] do
      resources :moves, only: [:new]
    end
    resources :moves, only: [:create]
    resources :factions, only: [:index, :show, :new, :create]
    resources :commanders, only: [:index, :new, :create] do
      member do
        patch :retire
      end
    end
  end
  resources :factions, only: [:destroy] do
    resources :unit_classes, only: [:new, :create, :destroy]
  end
  resources :users, only: [:show]
  resources :units, only: [:new, :create, :destroy]
  resources :systems, only: [:edit, :update]
  resources :links, only: [:update]

end
