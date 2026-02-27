Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Root → Dashboard (T-074)
  root 'dashboard#index'

  # Dashboard (FR-010–FR-014)
  get 'dashboard', to: 'dashboard#index', as: :dashboard

  # Transactions (FR-001–FR-005, FR-015–FR-019)
  resources :transactions, except: [:show]

  # Categories (FR-006–FR-009)
  resources :categories, except: [:show]

  # CSV Export (FR-020–FR-023)
  namespace :exports do
    get 'transactions', to: 'transactions#index', defaults: { format: :csv }
  end
end
