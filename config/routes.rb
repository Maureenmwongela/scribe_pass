Rails.application.routes.draw do
 
  root "home#index"

  resources :writing_tasks do
    resources :submissions, only: [:new, :create]
  end
  
  resources :submissions, only: [:index, :show]

  resources :registrations, only: [:new, :create], path: "register"

  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"

  delete "/logout", to: "sessions#destroy", as: :logout

  get "/dashboard", to: "dashboard#index", as: :dashboard

  get "/profile", to: "profiles#show", as: :profile
  get "/profile/edit", to: "profiles#edit", as: :edit_profile
  patch "/profile", to: "profiles#update"

end