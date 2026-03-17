Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#home"
  get "about",    to: "pages#about"
  get "principals",          to: "products#index", as: :principals
  get "principals/vanzetti", to: "products#vanzetti", as: :principals_vanzetti
  get "principals/manntek",  to: "products#manntek", as: :principals_manntek
  get "services",          to: "services#index"
  get "privacy",           to: "pages#privacy"
  get  "contact", to: "contacts#new"
  post "contact", to: "contacts#create"
  get  "contact/thank-you", to: "contacts#thank_you", as: :thank_you_contact
end
