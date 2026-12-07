Rails.application.routes.draw do
  resource :session, only: %i[new create destroy]

  get    "login",  to: "sessions#new",     as: :login
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout
end
