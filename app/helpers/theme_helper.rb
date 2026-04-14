module ThemeHelper
  THEMES = %w[modern luxury].freeze

  def current_theme
    t = cookies[:theme]
    THEMES.include?(t) ? t : "modern"
  end
end
