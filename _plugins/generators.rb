# Series table of contents: series.opml in the source root is the
# authored outline of series/topic branches, their titles, intros,
# sort behavior, and article reading order. It is distinct from the
# generated BonBon calendar at .well-known/toc.opml, which is never
# edited by hand. Future-dated outline entries are skipped until
# their posts publish, so navigation never links to a 404; an
# outline slug with no post file fails the build loudly.
#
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


  # Parse series.opml into branches keyed by tag. Each branch:
  # title, intro, sort, url, and ordered published post docs.
  def self.series_outline(site)
    require "rexml/document"
    path = File.join(site.source, "series.opml")
    return {} unless File.file?(path)

    by_slug = {}
    site.posts.docs.each do |post|
      slug = File.basename(post.path, ".md").sub(/\A\d{4}-\d{2}-\d{2}-/, "")
      by_slug[slug] = post
    end
    # Slugs of every post file, including future-dated ones Jekyll
    # holds back, so a queued post is skipped quietly while a typo
    # still fails the build.
    known = Dir.glob(File.join(site.source, "_posts", "*.md")).map do |file|
      File.basename(file, ".md").sub(/\A\d{4}-\d{2}-\d{2}-/, "")
    end

    doc = REXML::Document.new(File.read(path))
    branches = {}
    doc.elements.each("opml/body/outline") do |node|
      tag = node.attributes["tag"].to_s.strip
      next if tag.empty?

      intro = nil
      posts = []
      node.elements.each("outline") do |child|
        if child.attributes["type"] == "description"
          intro = child.attributes["text"].to_s.strip
          next
        end
        slug = child.attributes["slug"].to_s.strip
        next if slug.empty?
        unless known.include?(slug)
          raise "series.opml: no post file for slug #{slug.inspect} " \
                "in branch #{tag.inspect}"
        end
        post = by_slug[slug]
        posts << post if post && post.date <= site.time
      end
      branches[tag] = {
        "title" => node.attributes["text"].to_s.strip,
        "intro" => intro,
        "sort" => node.attributes["sort"].to_s.strip,
        "url" => node.attributes["url"].to_s.strip,
        "posts" => posts,
      }
    end
    branches
  end

  # Derive previous/next navigation from the outline. A post in
  # several branches keeps the first branch as its navigation chain.
  def self.apply_series_navigation(site, branches)
    branches.each_value do |branch|
      posts = branch["posts"]
      posts.each_with_index do |post, i|
        next if post.data["series_name"]

        post.data["series_name"] = branch["title"]
        post.data["series_url"] = branch["url"]
        if i.positive?
          prev = posts[i - 1]
          post.data["series_prev_title"] = prev.data["title"]
          post.data["series_prev_url"] = prev.url
        end
        if i < posts.length - 1
          nxt = posts[i + 1]
          post.data["series_next_title"] = nxt.data["title"]
          post.data["series_next_url"] = nxt.url
        end
      end
    end
  end

  class PaginationGenerator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      total = BlogGenerators.listing_pages(site)
      (2..total).each do |num|
        page = Jekyll::PageWithoutAFile.new(site, site.source, "blog/page#{num}", "index.html")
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

      # Day pages (Dec 19, 2026): one page per day with posts at
      # /YYYY/MM/DD/, oldest first, prev/next skipping empty days.
      days = {}
      site.posts.docs.each do |post|
        key = [post.date.year, post.date.month, post.date.day]
        (days[key] ||= []) << post
      end
      sorted_days = days.keys.sort
      site.config["day_pages"] = sorted_days.map { |(y, m, d)| format("/%04d/%02d/%02d/", y, m, d) }
      notes = site.data["day_notes"] || {}
      sorted_days.each_with_index do |(year, month, day), i|
        date = Date.new(year, month, day)
        label = date.strftime("%A, %B %-d, %Y")
        page = Jekyll::PageWithoutAFile.new(site, site.source, format("%04d/%02d/%02d", year, month, day), "index.html")
        page.data["layout"] = "day"
        page.data["title"] = label
        page.data["description"] = "Everything Seán Reiser published on #{label}."
        page.data["day_label"] = label
        day_posts = days[[year, month, day]].sort_by(&:date)
        # Pinned post rides the most recent day page only (Dec 30, 2026),
        # below the date, and leaves that day's list so it never doubles.
        if i == sorted_days.length - 1
          pinned = BlogGenerators.active_pinned(site)
          page.data["pinned_posts"] = pinned
          day_posts = day_posts - pinned
        end
        page.data["day_posts"] = day_posts
        entry = notes[date.strftime("%Y-%m-%d")] || {}
        page.data["day_subhead"] = entry["subhead"]
        page.data["day_note"] = entry["note"]
        if i.positive?
          py, pm, pd = sorted_days[i - 1]
          page.data["day_prev_url"] = format("/%04d/%02d/%02d/", py, pm, pd)
          page.data["day_prev_label"] = Date.new(py, pm, pd).strftime("%A, %B %-d, %Y")
          page.data["day_prev_short"] = Date.new(py, pm, pd).strftime("%B %-d")
        end
        if i < sorted_days.length - 1
          ny, nm, nd = sorted_days[i + 1]
          page.data["day_next_url"] = format("/%04d/%02d/%02d/", ny, nm, nd)
          page.data["day_next_label"] = Date.new(ny, nm, nd).strftime("%A, %B %-d, %Y")
          page.data["day_next_short"] = Date.new(ny, nm, nd).strftime("%B %-d")
        end
        page.data["md_path"] = format("/%04d/%02d/%02d/index.md", year, month, day)
        page.data["share_title"] = label
        page.content = ""
        site.pages << page
      end

      # /today redirects to the most recent day page (Dec 20, 2026).
      if sorted_days.any?
        ty, tm, td = sorted_days.last
        today_page = Jekyll::PageWithoutAFile.new(site, site.source, "today", "index.html")
        today_page.data["layout"] = "redirect"
        today_page.data["redirect_to"] = format("/%04d/%02d/%02d/", ty, tm, td)
        today_page.data["title"] = "Today"
        today_page.content = ""
        site.pages << today_page
      end

      months.each do |(year, month), _posts|
        label = Date.new(year, month, 1).strftime("%B %Y")
        page = Jekyll::PageWithoutAFile.new(site, site.source, "archives", format("%04d-%02d.html", year, month))
        page.data["layout"] = "archive_month"
        page.data["title"] = label
        page.data["description"] = "All posts from #{label}."
        page.data["archive_year"] = year
        page.data["archive_month"] = month
        page.data["archive_label"] = label
        page.data["archive_days"] = sorted_days.select { |(y, m, _d)| y == year && m == month }.reverse.map do |(y, m, d)|
          { "url" => format("/%04d/%02d/%02d/", y, m, d),
            "label" => Date.new(y, m, d).strftime("%A, %B %-d, %Y"),
            "count" => days[[y, m, d]].length }
        end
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
      branches = BlogGenerators.series_outline(site)
      BlogGenerators.apply_series_navigation(site, branches)
      site.config["topic_meta"] = branches.transform_values do |b|
        { "title" => b["title"], "intro" => b["intro"] }
      end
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
        branch = branches[tag]
        info = branch ? { "title" => branch["title"], "intro" => branch["intro"] } : {}
        page = Jekyll::PageWithoutAFile.new(site, site.source, "topics", "#{slug}.html")
        page.data["layout"] = "topic"
        page.data["title"] = info["title"] || label
        page.data["description"] = "Posts about #{tag}."
        page.data["topic_tag"] = tag
        page.data["topic_label"] = info["title"] || label
        page.data["topic_intro"] = info["intro"]
        page.data["topic_posts"] = branch["posts"] if branch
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
