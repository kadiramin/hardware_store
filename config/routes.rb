Rails.application.routes.draw do
  devise_for :users, skip: [ :registrations ]

  scope "(:locale)", locale: /en|ar/ do
    root "dashboard#index"

    resources :products

    resources :product_registrations,
              only: [ :new, :create ]

    resources :customers

    resources :employees, controller: "users"

    resources :orders do
      member do
        patch :fulfill
        patch :cancel
        get :invoice
      end

      resources :payments, only: [ :create, :destroy ]
      resources :returns, controller: "customer_returns", only: [ :new, :create ]
    end

    resources :returns, controller: "customer_returns", only: [ :index, :show ]

    resources :imports, only: [ :new, :create ]
  end
end
