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
  end
  resources :users, only: [:show]
  resources :systems, only: [:edit, :update]
  resources :links, only: [:update]

end
