Rails.application.routes.draw do
  scope "(:locale)", locale: /en|ar/ do
    root "dashboard#index"

    resources :products

    resources :product_registrations,
              only: [:new, :create]
  end
end
