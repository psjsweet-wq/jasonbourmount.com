# Jason Bourmount Website — Project Master Document

## Project Overview
Corporate brochure website for **Jason Bourmount** — exclusive Korean/Japanese agent for:
- **Vanzetti Engineering** (Italy, 1984) — Cryogenic pumps for LNG marine FGSS
- **MannTek** (Sweden, 1977) — LNG transfer systems, dry disconnect couplings

## Tech Stack
- Ruby 3.4.13 + Rails 8.1.2
- Tailwind CSS 4.x (`tailwindcss-rails` gem)
- Hotwire (Turbo Drive + Stimulus)
- **NO DATABASE** (`--skip-active-record`)
- Propshaft (asset pipeline) + Thruster (compression/caching)
- Product data: YAML files in `data/products/`
- i18n: `config/locales/en.yml`, `kr.yml`

## Ruby Environment
- Ruby version manager: **rbenv**
- Required Ruby: **3.4.13** (specified in `.ruby-version`)
- Rails app directory: `jason_bourmount/`
- All Ruby/Rails commands must run inside `jason_bourmount/`
- Shell commands require rbenv initialization:
```bash
cd jason_bourmount && eval "$(rbenv init -)" && <command>
```
- Server start: `bin/rails server -p 3000`
- Do NOT use system Ruby (`/usr/bin/ruby` = 2.6) — always verify with `ruby --version` showing 3.4.13

## Design System
```
Colors:
  Primary:    Navy (#0A1628)
  Navy Light: #1A2A45
  Accent:     Ice Blue (#1565C0)
  CTA:        Teal (#00897B)
  CTA Alt:    Orange (#FF6D00)
  Background: White (#FFFFFF), Light Gray (#F5F5F5)

Typography:
  Font:     Inter (headings) + Noto Sans KR (Korean)
  Headings: font-weight 700/600
  Body:     font-weight 400, 16px base

Components:
  Border radius: 12px (cards), 8px (buttons)
  Shadows:       0 2px 8px rgba(0,0,0,0.08) default, elevation on hover
  Transitions:   all 0.3s ease
  Max width:     1200px centered
  Section padding: 80px vertical (desktop), 48px (mobile)

Style Reference: firstdigital.co.jp — clean, spacious, corporate consulting aesthetic
```

## Tailwind Theme (app/assets/stylesheets/tailwind/application.css)
```css
@import "tailwindcss";

@theme {
  --color-navy: #0A1628;
  --color-navy-light: #1A2A45;
  --color-ice-blue: #1565C0;
  --color-teal: #00897B;
  --color-warm-orange: #FF6D00;
  --color-light-gray: #F5F5F5;
  --font-sans: 'Inter', 'Noto Sans KR', system-ui, sans-serif;
}

@layer components {
  .btn-primary {
    @apply bg-teal text-white px-6 py-3 rounded-lg font-semibold
           hover:bg-teal/90 transition-colors duration-200;
  }
  .btn-outline {
    @apply border-2 border-white text-white px-6 py-3 rounded-lg font-semibold
           hover:bg-white hover:text-navy transition-colors duration-200;
  }
  .section-title {
    @apply text-3xl lg:text-4xl font-bold text-navy mb-4;
  }
  .card {
    @apply bg-white rounded-xl shadow-md hover:shadow-lg
           transition-shadow duration-300 overflow-hidden;
  }
}
```

## Directory Structure
```
jason_bourmount/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb    # locale switching
│   │   ├── pages_controller.rb          # Home, About
│   │   ├── products_controller.rb       # Products Top, Vanzetti, MannTek
│   │   ├── services_controller.rb       # Services Top
│   │   └── contacts_controller.rb       # Contact form
│   ├── helpers/
│   │   └── products_helper.rb           # YAML data loading
│   ├── views/
│   │   ├── layouts/application.html.erb
│   │   ├── pages/ (home, about)
│   │   ├── products/ (index, vanzetti, manntek)
│   │   ├── services/ (index)
│   │   ├── contacts/ (new, thank_you)
│   │   └── shared/ (_header, _footer, _cta_banner, _product_card)
│   └── javascript/controllers/          # Stimulus controllers
├── config/
│   ├── routes.rb
│   └── locales/ (en.yml, kr.yml)
├── data/products/ (vanzetti.yml, manntek.yml)
└── app/assets/images/products/
```

## Routes
```ruby
Rails.application.routes.draw do
  scope "(:locale)", locale: /en|kr/ do
    root "pages#home"
    get "about",    to: "pages#about"
    get "products",          to: "products#index"
    get "products/vanzetti", to: "products#vanzetti"
    get "products/manntek",  to: "products#manntek"
    get "services",          to: "services#index"
    get  "contact", to: "contacts#new"
    post "contact", to: "contacts#create"
  end
end
```

## YAML Data Helper
```ruby
module ProductsHelper
  def load_products(brand)
    file = Rails.root.join("data", "products", "#{brand}.yml")
    data = YAML.load_file(file, permitted_classes: [Symbol])
    data["products"]
  end

  def product_text(product, field)
    value = product.dig(field.to_s)
    if value.is_a?(Hash)
      value[I18n.locale.to_s] || value["en"]
    else
      value
    end
  end
end
```

## i18n Setup
```ruby
# config/application.rb
config.i18n.available_locales = [:en, :kr]
config.i18n.default_locale = :en
```

## All text in views MUST use t() helper for bilingual support.
