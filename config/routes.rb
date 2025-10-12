Rails.application.routes.draw do
  root "dashboard#index"
  
  get "dashboard", to: "dashboard#index"
  
  resources :email_files, only: [:index, :new, :create, :show] do
    member do
      post :reprocess
    end
  end
  
  resources :customers, only: [:index, :show]
  
  resources :processing_logs, only: [:index, :show]
  
  get "up" => "rails/health#show", as: :rails_health_check
end
