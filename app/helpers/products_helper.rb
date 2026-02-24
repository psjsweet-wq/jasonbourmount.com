module ProductsHelper
  def load_products(brand)
    Rails.cache.fetch("products/#{brand}", expires_in: 1.hour) do
      file = Rails.root.join("data", "products", "#{brand}.yml")
      return [] unless File.exist?(file)

      data = YAML.load_file(file, permitted_classes: [Symbol])
      data&.fetch("products", []) || []
    end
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
