Rails.application.routes.draw do
  scope "(:locale)", locale: /en|ar/ do
    root "dashboard#index"

    resources :products

    resources :product_registrations,
              only: [ :new, :create ]

    resources :customers

    resources :orders do
      member do
        patch :fulfill
        patch :cancel
      end

      resources :payments, only: [ :create, :destroy ]
    end
  end
end
