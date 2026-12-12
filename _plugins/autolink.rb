# Autolink bare URLs in rendered HTML, as the hand-built site did.
# Post sources keep bare URLs (how they are dictated); short posts end
# with one, long posts may carry them inline. Attribute values are
# never touched: a URL is only linked when preceded by whitespace or
# a closing angle bracket, never by a quote or equals sign.
# feed.xml is skipped: RSS descriptions keep the bare URL as text.

module BlogAutolink
  URL_RE = %r{(?<=[\s>])(https?://[^\s<]+)}

  def self.autolink(html)
    html.gsub(URL_RE) do |url|
      trailing = +""
      while url =~ /[.,;:!?]\z/ && !url.end_with?(".html", ".md", ".xml")
        trailing = url[-1] + trailing
        url = url[0...-1]
      end
      %(<a href="#{url}">#{url}</a>#{trailing})
    end
  end
end

Jekyll::Hooks.register [:pages, :documents], :post_render do |item|
  next if item.url == "/feed.xml"
  next unless item.output_ext == ".html"

  item.output = BlogAutolink.autolink(item.output)
end
