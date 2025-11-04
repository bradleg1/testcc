Rails.application.routes.draw do
  devise_for :users

  # API routes for MCP integration
  namespace :api do
    namespace :v1 do
      # AI Query endpoints for MCP/Chat interface
      get "ai/overview", to: "ai_query#company_overview"
      post "ai/query", to: "ai_query#query"
      get "ai/activity", to: "ai_query#activity_feed"
      get "ai/alerts", to: "ai_query#alerts"

      # Invoice management
      resources :invoices do
        member do
          post :approve
          post :mark_as_paid
        end
        collection do
          get :summary
        end
      end

      # Order management
      resources :orders do
        collection do
          post :auto_generate
        end
      end

      # Additional resources (to be implemented)
      resources :venues, only: [:index, :show]
      resources :suppliers, only: [:index, :show]
      resources :products, only: [:index, :show]
      resources :inventory_items, only: [:index, :show, :update]
      resources :price_changes, only: [:index, :show]
      resources :notifications, only: [:index, :show, :update]
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Root path
  root to: redirect("/api/v1/ai/overview")
end
