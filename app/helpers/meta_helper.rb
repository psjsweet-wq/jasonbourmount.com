module MetaHelper
  def meta_title(title = nil)
    base = "Jason Bourmount"
    if title.present?
      content_for(:title, "#{title} | #{base}")
      content_for(:meta_title, "#{title} | #{base}")
    else
      content_for(:title, base)
      content_for(:meta_title, base)
    end
  end

  def meta_description(description)
    content_for(:meta_description, description)
  end

  def meta_og(type: "website", image: nil)
    content_for(:og_type, type)
    content_for(:og_image, image) if image.present?
  end
end
