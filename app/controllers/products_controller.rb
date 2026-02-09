class ProductsController < ApplicationController
  include ProductsHelper

  def index
    @vanzetti_products = load_products("vanzetti")
    @manntek_products = load_products("manntek")
  end

  def vanzetti
    @products = load_products("vanzetti")
  end

  def manntek
    @products = load_products("manntek")
  end
end
