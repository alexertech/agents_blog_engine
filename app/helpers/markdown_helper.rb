module MarkdownHelper
  def render_markdown(text)
    return "" if text.blank?

    html = Commonmarker.to_html(text, options: { render: { unsafe: false } })
    sanitize(html)
  end
end
