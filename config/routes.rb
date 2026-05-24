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
    resource :recommendation, only: [ :create, :destroy ], controller: :recommendations
  end
  resources :work_favorites, only: [ :index ]
  resources :works do
    resource :cover_generator, only: [ :new, :create ]
    resource :cover, only: [ :destroy ], controller: :work_covers
    resource :favorite, only: [ :create, :destroy ], controller: :work_favorites
    resource :recommendation, only: [ :create, :destroy ], controller: :recommendations
    resources :chapters, only: [ :new, :edit, :create, :update, :destroy ]
    resources :pages, only: [ :show, :new, :edit, :create, :update, :destroy ] do
      resource :recommendation, only: [ :create, :destroy ], controller: :recommendations
    end
    post "pages/:page_id/image_attachments", to: "image_attachments#create", as: :page_image_attachments
    resources :content_blocks, only: [ :create, :update, :destroy ]
    resources :share_invitations, only: [ :create, :destroy ]
    resources :work_revisions, only: [ :index ]
  end
  resources :image_attachments, only: [ :show ]
  post "reader/:work_id/content", to: "reader_content#work", as: :reader_content
  post "works/:work_id/pages/:page_id/reader_content", to: "reader_content#page", as: :work_page_reader_content
  resources :reader, only: [ :show ], param: :work_id
  resources :explore, only: [ :index ]

  namespace :admin do
    resources :users, only: [ :index, :update ]
    resources :works, only: [ :index, :update ]
    resource :settings, only: [ :show ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
  get ":slug", to: "author_works#show", as: :author_works, constraints: { slug: /[a-z0-9][a-z0-9_-]*/ }
end
