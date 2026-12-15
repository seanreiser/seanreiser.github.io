# Generators: listing pagination pages (page2, page3, ...), the
# monthly archive pages, and topic pages. Everything derives from the
# posts themselves; there is no separate article list to drift.
#
# Topic pages (decided Dec 12, 2026): one generated page per tag
# listed in `topic_pages` in _config.yml, at /topics/<slug>.html with
# a Markdown twin at /topics/<slug>.md. The page is generated from
# the tag — no hardcoded post list, no hand-written intro — so any
# future post carrying the tag appears automatically, newest first.
# This is the standard design for all topic pages; enabling another
# topic is a config change, not new code. Topics has not officially
# returned and the minimum-posts rule is undecided, so only
# hand-picked tags are enabled.
#
# Listing maths (feature lock, Dec 11 2026): 10 entries per page; a
# pinned post sits above page 1 and the second page first appears at
# the 11th post. So page 1 shows the pinned post(s) plus enough newest
# other posts to fill 10 slots, and the rest flow onto later pages.

module BlogGenerators
  PER_PAGE = 10

  def self.active_pinned(site)
    today = site.time.to_date
    site.posts.docs.select do |post|
      next false unless post.data["pinned"]
      from_date = post.data["pinned_from"]
      next false if from_date && from_date.to_date > today
      until_date = post.data["pinned_until"]
      until_date.nil? || until_date.to_date >= today
    end
  end

  def self.listing_pages(site)
    pinned = active_pinned(site)
    others = site.posts.docs - pinned
    first_capacity = PER_PAGE - pinned.length
    first_capacity = 0 if first_capacity.negative?
    remaining = others.length - first_capacity
    extra = remaining.positive? ? (remaining.to_f / PER_PAGE).ceil : 0
    1 + extra
  end

  class PaginationGenerator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      total = BlogGenerators.listing_pages(site)
      (2..total).each do |num|
        page = Jekyll::PageWithoutAFile.new(site, site.source, "page#{num}", "index.html")
        page.data["layout"] = "home"
        page.data["listing_page"] = num
        page.data["title"] = "Page #{num}"
        page.data["description"] = "Older posts, page #{num}."
        page.content = ""
        site.pages << page
      end
    end
  end

  class ArchivesGenerator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      months = {}
      site.posts.docs.each do |post|
        key = [post.date.year, post.date.month]
        (months[key] ||= []) << post
      end

      index = Jekyll::PageWithoutAFile.new(site, site.source, "", "archives.html")
      index.data["layout"] = "archive_index"
      index.data["title"] = "Archives"
      index.data["description"] = "Browse all posts by month."
      index.data["md_path"] = "/archives.md"
      index.data["share_title"] = "Archives"
      index.content = ""
      site.pages << index

      months.each do |(year, month), _posts|
        label = Date.new(year, month, 1).strftime("%B %Y")
        page = Jekyll::PageWithoutAFile.new(site, site.source, "archives", format("%04d-%02d.html", year, month))
        page.data["layout"] = "archive_month"
        page.data["title"] = label
        page.data["description"] = "All posts from #{label}."
        page.data["archive_year"] = year
        page.data["archive_month"] = month
        page.data["archive_label"] = label
        page.data["md_path"] = format("/archives/%04d-%02d.md", year, month)
        page.data["share_title"] = label
        page.content = ""
        site.pages << page
      end
    end
  end

  class TopicsGenerator < Jekyll::Generator
    safe true
    priority :low

    # Enabled topics: featured (always) plus any tag on at least
    # `minimum` published posts. Data lives in _data/topics.json so
    # the Markdown builder reads the same source.
    def generate(site)
      data = site.data["topics"] || {}
      featured = Array(data["featured"]).map { |t| t.to_s.strip }.reject(&:empty?)
      minimum = (data["minimum"] || 3).to_i
      meta = data["meta"] || {}
      counts = Hash.new(0)
      site.posts.docs.each do |post|
        Array(post.data["tags"]).each { |tag| counts[tag.to_s] += 1 }
      end
      enabled = (featured + counts.select { |_, n| n >= minimum }.keys).uniq
      site.config["enabled_topics"] = enabled
      site.config["topic_counts"] = counts

      enabled.each do |tag|
        slug = Jekyll::Utils.slugify(tag)
        label = tag[0].upcase + tag[1..]
        info = meta[tag] || {}
        page = Jekyll::PageWithoutAFile.new(site, site.source, "topics", "#{slug}.html")
        page.data["layout"] = "topic"
        page.data["title"] = info["title"] || label
        page.data["description"] = "Posts about #{tag}."
        page.data["topic_tag"] = tag
        page.data["topic_label"] = info["title"] || label
        page.data["topic_intro"] = info["intro"]
        page.data["md_path"] = "/topics/#{slug}.md"
        page.data["share_title"] = info["title"] || label
        page.content = ""
        site.pages << page
      end

      index = Jekyll::PageWithoutAFile.new(site, site.source, "", "topics.html")
      index.data["layout"] = "topics_index"
      index.data["title"] = "Topics"
      index.data["description"] = "Topics Seán Reiser writes about."
      index.data["md_path"] = "/topics.md"
      index.data["share_title"] = "Topics"
      index.content = ""
      site.pages << index
    end
  end
end
