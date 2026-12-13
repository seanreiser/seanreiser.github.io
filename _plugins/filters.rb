# Custom Liquid filters for the SeanReiser.com blog.
require "erb"
require "cgi"

module BlogFilters
  # Percent-encode exactly like the hand-built site did (space = %20,
  # apostrophe = %27, newline = %0A).
  def share_encode(input)
    ERB::Util.url_encode(input.to_s)
  end

  def _paragraphs(input)
    text = input.to_s.dup
    text = text.gsub(%r{</p>}i, "\n\n").gsub(%r{<br\s*/?>}i, "\n")
    text = text.gsub(/<[^>]+>/, "")
    text = CGI.unescapeHTML(text)
    text = text.gsub(/\[([^\]]*)\]\([^)]*\)/, '\1')
    text.split(/\n\s*\n/).map { |p| p.strip }.reject(&:empty?)
  end

  # Plain text of a post body, trailing bare-URL paragraph dropped
  # (share text for short posts).
  def plain_text(input)
    paras = _paragraphs(input)
    paras.pop if paras.any? && paras.last =~ %r{\Ahttps?://\S+\z}
    paras.join("\n\n")
  end

  # Plain text including a trailing bare URL (RSS short-post bodies).
  def plain_text_full(input)
    _paragraphs(input).join("\n\n")
  end

  def reading_time(input)
    words = plain_text_full(input).split.length
    minutes = (words / 200.0).ceil
    minutes = 1 if minutes < 1
    "#{minutes} minute read"
  end

  # Meta description from a post body: the first paragraph only, never
  # into the second. A short first paragraph stands whole; a long one
  # is cut at the last sentence ending within the limit.
  def meta_description(input, limit = 200)
    para = _paragraphs(input).first.to_s.gsub(/\s+/, " ").strip
    return para if para.length <= limit

    cut = para[0, limit]
    # Last sentence ending within the limit: punctuation, space, then a
    # capital (so abbreviations like "U.S. government" don't count).
    idx = nil
    cut.scan(/[.!?] (?=[A-Z0-9"“'])/) { idx = Regexp.last_match.begin(0) }
    return cut[0, idx + 1] if idx

    space = cut.rindex(" ")
    space ? "#{cut[0, space]}…" : "#{cut}…"
  end

  # BonBon demo address for a Markdown page absolute URL.
  def bonbon_demo(md_absolute_url)
    "https://demo.bonbonweb.org/?url=#{ERB::Util.url_encode(md_absolute_url.to_s)}"
  end
end

Liquid::Template.register_filter(BlogFilters)
