Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "registrations", sessions: "sessions" }

  root "public/pages#landing"
  get "/how-it-works",        to: "public/pages#how_it_works",        as: :how_it_works
  get "/pricing",             to: "public/pages#pricing",             as: :pricing
  get "/about",               to: "public/pages#about",               as: :about
  get "/concierge",           to: "public/pages#concierge",           as: :concierge
  get "/cancellation-policy", to: "public/pages#cancellation_policy", as: :cancellation_policy

  namespace :homeowner, path: "dashboard" do
    root "dashboard#index"
    resources :properties do
      resources :invitations, only: [:new, :create]
    end
    resources :bookings, only: [:index] do
      member do
        patch :confirm
        patch :decline
      end
    end
    resources :invitations, only: [:update]   # revoke
  end

  namespace :guest do
    root "dashboard#index"
    get "/explore", to: "explore#index"
    resources :properties, only: [:show] do
      resources :bookings, only: [:new, :create]
    end
    resources :bookings, only: [:index, :update]   # update = cancel
  end

  get  "/invitations/:token",        to: "invitations#show",   as: :invitation
  post "/invitations/:token/accept", to: "invitations#accept", as: :accept_invitation

  get   "/settings", to: "settings#show",   as: :settings
  patch "/settings", to: "settings#update"

  post "/switch/homeowner", to: "settings#switch_to_homeowner", as: :switch_to_homeowner
  post "/switch/guest",     to: "settings#switch_to_guest",     as: :switch_to_guest

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
