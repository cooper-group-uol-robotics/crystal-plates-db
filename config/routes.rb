Rails.application.routes.draw do
  # Settings
  get "/settings", to: "settings#index"
  patch "/settings", to: "settings#update"
  post "/settings/test_connection", to: "settings#test_connection"
  post "/settings/test_conventional_cell_api", to: "settings#test_conventional_cell_api"
  post "/settings/test_sciformation_credentials", to: "settings#test_sciformation_credentials"
  post "/settings/test_sciformation_cookie", to: "settings#test_sciformation_cookie"  # Deprecated
  get "/api/v1/settings/sciformation_cookie", to: "settings#get_sciformation_cookie"  # Deprecated

  resources :stock_solutions do
    collection do
      get :search
    end
  end

  resources :points_of_interest do
    collection do
      get :by_type
      get :recent
    end
  end

  resources :chemicals do
    collection do
      post :import_from_sciformation
      get :search
    end
  end
  
  resources :wells do
    member do
      get :images
      get :content_form
      get :spatial_correlations
      get :calorimetry_datasets
      get :custom_attributes
      patch :update_content
      delete "content/:content_id", to: "wells#remove_content", as: "remove_content"
    end
    collection do
      post :bulk_add_content
    end
    resources :images, except: [ :index ] do
      resources :point_of_interests, except: [ :new, :edit ] do
        collection do
          post :auto_segment
          get :auto_segment_status
        end
      end
    end
    resources :pxrd_patterns, only: [ :index, :new, :create ]
    resources :calorimetry_datasets, only: [ :index, :new, :create ]
    resources :scxrd_datasets, only: [ :index, :new, :create ] do
      # Keep only well-scoped collection operations - no individual dataset member actions
    end
    resources :well_contents do
      collection do
        delete :destroy_all
      end
    end
  end

  # Standalone PXRD pattern routes for AJAX calls and global index
  resources :pxrd_patterns, only: [ :index, :show, :new, :create, :edit, :update, :destroy ] do
    member do
      get :plot
    end
  end

  # Calorimetry routes
  resources :calorimetry_experiments

  # Standalone calorimetry dataset routes for AJAX calls and global index
  resources :calorimetry_datasets, only: [ :index, :show, :new, :create, :edit, :update, :destroy ] do
    member do
      get :plot
    end
  end

  # Standalone SCXRD dataset routes - all individual dataset operations
  resources :scxrd_datasets, only: [ :index, :show, :new, :create, :edit, :update, :destroy ] do
    member do
      get :download
      get :download_peak_table
      get :crystal_image
      get :structure_file
      get :processing_log

      get :image_data
      get :peak_table_data
      get :g6_similar
      post :csd_search
      get :similarity_counts
    end
    resources :indexing_solutions, only: [ :index, :show, :create, :destroy ]
    resources :diffraction_images, only: [ :index, :show ] do
      member do
        get :image_data
        get :parsed_image_data
        get :download
      end
    end
  end
  resources :plates do
    collection do
      get :deleted
      get :builder
      post :create_from_builder
      get :check_chemical_cas
      get "load_for_builder/:barcode", action: :load_for_builder, as: :load_for_builder
      post :save_well_from_builder
    end
    member do
      patch :restore
      delete :permanent_delete
      post :bulk_upload_contents
      get :download_contents_csv
      post :bulk_upload_attributes
      get :download_attributes_csv
    end
  end

  resources :locations do
    collection do
      get :grid
      post :initialise_carousel
    end
  end

  # Pages routes
  get "pages/home", to: "pages#home"
  get "api/docs", to: "pages#api_docs"

  root "plates#index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.

  # API Routes
  namespace :api do
    namespace :v1 do
      resources :stock_solutions
      resources :chemicals, only: [] do
        collection do
          get :search
        end
      end
      resources :plates, param: :barcode do
        member do
          post :move_to_location
          post :unassign_location
          get :location_history
          get :points_of_interest
          get "images/download", to: "images#export_plate", as: :download_images
        end
        resources :calorimetry_experiments, only: [ :index, :create ]
        resources :custom_attributes, only: [ :index, :create, :destroy ] do
          member do
            post :add_to_all_wells
          end
        end
        resources :wells, only: [ :index, :show, :create, :update, :destroy ] do
          resources :images, only: [ :index, :show, :create, :update, :destroy ] do
            member do
              get :download
            end
            resources :points_of_interest, only: [ :index, :show, :create, :update, :destroy ]
          end
          resources :pxrd_patterns, only: [ :index, :create ]
          resources :scxrd_datasets, only: [ :index, :create ] do
            collection do
              get :spatial_correlations
              get :search
            end
          end
          resources :calorimetry_datasets, only: [ :index, :create ]
          resources :well_scores, only: [ :index, :create, :update, :destroy ]
        end
      end

      resources :locations do
        collection do
          get :carousel
          get :special
        end
        member do
          get :current_plates
          get :history
          post :unassign_all_plates
        end
      end

      resources :wells, only: [ :index, :show, :create, :update, :destroy ] do
        resources :images, only: [ :index, :show, :create, :update, :destroy ] do
          member do
            get :download
          end
          resources :points_of_interest, only: [ :index, :show, :create, :update, :destroy ]
        end
        resources :pxrd_patterns, only: [ :index, :create ]
        resources :scxrd_datasets, only: [ :index, :create ] do
          collection do
            get :spatial_correlations
            get :search
          end
        end
        resources :calorimetry_datasets, only: [ :index, :create ]
      end

      resources :pxrd_patterns, only: [ :index, :show, :create, :update, :destroy ] do
        member do
          get :data
        end
        collection do
          post "plate/:barcode/well/:well_string", action: :upload_to_well, as: :upload_to_well
        end
      end

      resources :images, only: [ :index, :show, :create, :update, :destroy ] do
        collection do
          post "plate/:barcode/well/:well_string", action: :upload_to_well, as: :upload_to_well
        end
      end

      # Standalone SCXRD dataset routes - all individual dataset operations
      resources :scxrd_datasets, only: [ :index, :show, :create, :update, :destroy ] do
        member do
          get :crystal_image
          get :image_data
          get :peak_table_data
        end
        collection do
          post :upload_archive
          post "plate/:barcode/well/:well_string", action: :upload_to_well, as: :upload_to_well
        end
        resources :indexing_solutions, only: [ :index, :show, :create, :destroy ]
        resources :diffraction_images, only: [ :index, :show ] do
          member do
            get :image_data
            get :parsed_image_data
            get :download
          end
        end
      end

      # Standalone Calorimetry routes
      resources :calorimetry_experiments, only: [ :index, :show, :create, :update, :destroy ]

      resources :calorimetry_datasets, only: [ :index, :show, :create, :update, :destroy ] do
        member do
          get :datapoints
        end
      end

      resources :points_of_interest do
        collection do
          get :by_type
          get :recent
          get :crystals
          get :particles
          get "/", to: "points_of_interest#index_standalone"
        end
      end

      # Standalone resources
      resources :custom_attributes, only: [ :index, :create, :update, :destroy ] do
        collection do
          get :search  # For autocomplete suggestions
          get :global  # Get global attributes only
        end
      end

      # Utility endpoints
      get :health, to: "health#show"
      get :stats, to: "stats#show"
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
