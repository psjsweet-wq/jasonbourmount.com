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
end
