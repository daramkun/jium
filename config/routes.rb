Rails.application.routes.draw do
  root "explore#index"

  resource :registration, only: [ :new, :create ]
  resource :session, only: [ :new, :create, :destroy ]
  resource :settings, only: [ :show, :update, :destroy ]
  resources :authors, only: [ :index ] do
    collection do
      get :favorites
    end
    resource :favorite, only: [ :create, :destroy ], controller: :author_favorites
  end
  resources :work_favorites, only: [ :index ]
  resources :works do
    resource :favorite, only: [ :create, :destroy ], controller: :work_favorites
    resources :chapters, only: [ :new, :edit, :create, :update, :destroy ]
    resources :pages, only: [ :show, :new, :edit, :create, :update, :destroy ]
    post "pages/:page_id/image_attachments", to: "image_attachments#create", as: :page_image_attachments
    resources :content_blocks, only: [ :create, :update, :destroy ]
    resources :share_invitations, only: [ :create, :destroy ]
    resources :work_revisions, only: [ :index ]
  end
  resources :image_attachments, only: [ :show ]
  resources :reader, only: [ :show ], param: :work_id
  resources :explore, only: [ :index ]

  namespace :admin do
    resources :users, only: [ :index, :update ]
    resources :works, only: [ :index, :update ]
    resource :settings, only: [ :show ]
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
