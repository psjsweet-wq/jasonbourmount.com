class ProductsController < ApplicationController
  include ProductsHelper

  def index; end

  def vanzetti
    @products = load_products("vanzetti")
  end

  def manntek
    @products = load_products("manntek")
  end
end
