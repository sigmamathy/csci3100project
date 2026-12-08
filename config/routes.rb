Rails.application.routes.draw do
  get "upload/new"
  get "upload/create"
  get "requests/show"
  get "requests/accept"
  get "requests/decline"
  root "sessions#new"

  get    "login",  to: "sessions#new",     as: :login
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  get  "home",                to: "home#index",       as: :home
  get  "search",              to: "search#index",     as: :search
  get  "search/:id",          to: "search#show",      as: :search_item
  delete "search/:id",        to: "search#destroy",   as: :delete_lost_item
  post "search/:id/requests", to: "search#create",    as: :search_item_requests
  get  "records",             to: "records#index",    as: :records
  delete "records/:id",       to: "records#destroy",  as: :cancel_request

  get   "request/:id",         to: "requests#show",    as: :review_request
  delete "request/:id",        to: "requests#destroy", as: :delete_request_record
  patch "request/:id/accept",  to: "requests#accept",  as: :accept_request
  patch "request/:id/decline", to: "requests#decline", as: :decline_request

  get  "upload", to: "upload#new",    as: :upload
  post "upload", to: "upload#create"
end
