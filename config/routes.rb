Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  scope "(:locale)", locale: /en|kr/ do
    root "pages#home"
    get "about",    to: "pages#about"
    get "products",          to: "products#index"
    get "products/vanzetti", to: "products#vanzetti"
    get "products/manntek",  to: "products#manntek"
    get "services",          to: "services#index"
    get  "contact", to: "contacts#new"
    post "contact", to: "contacts#create"
    get  "contact/thank-you", to: "contacts#thank_you", as: :thank_you_contact
  end
end
