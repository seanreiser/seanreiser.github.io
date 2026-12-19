# Publishing workflow (new system, Dec 11, 2026)

The site repo (`seanreiser.github.io`) is Jekyll source. One push to
`main` runs GitHub Actions: Jekyll builds the HTML into `_site`, then
`_tools/build_markdown.py` generates the Markdown (BonBon) version into
the same `_site`, then the whole thing deploys to GitHub Pages.
Markdown files never sit in the source tree, so Jekyll never renders
them. There is no separate article list: everything derives from
`_posts/` front matter.

## Adding a post

1. Create `_posts/YYYY-MM-DD-<slug>.md` with front matter:

   Long post:

   ```yaml
   ---
   title: "The Post Title"
   subtitle: "Optional deck under the title"
   date: 2026-12-11 12:00:00 -0500
   type: long
   tags: [privacy, encryption]
   description: "First sentence of the post."
   ---
   ```

   Short post (title carries the date, topic is the short label):

   ```yaml
   ---
   title: "Short post — December 11, 2026: Cryptography researchers push back"
   topic: "Cryptography researchers push back"
   date: 2026-12-11 17:12:00 -0500
   type: short
   tags: [AI, encryption, security, open source]
   description: "First paragraph of the post."
   ---
   ```

   `subtitle` is optional and long-post only. It is metadata, not a
   first body paragraph: the article page shows it under the title,
   the listing shows title, subtitle, then the first real paragraph
   before Continue reading, and the Markdown twin and both RSS feeds
   carry it before the body. It is not the meta description; keep
   `description` separate. Structured data exposes it as
   `alternativeHeadline`.

   Articles tagged `AI tips` automatically get the "Support these AI
   tips" closing note after the body on the article page, in the
   expanded listing, in the Markdown twin and Markdown home page, and
   in both RSS feeds. The HTML wording lives in
   `_includes/ai_tips_closing_note.html`; the Markdown builder carries
   the matching Markdown wording. Update both if the referral offer
   changes.

   The slug in the filename becomes the address:
   `/YYYY/MM/DD/<slug>.html` and the `.md` twin beside it. Ask Seán
   for tags if they cannot be derived. `description` is the meta/OG
   description: first sentence for long posts, first paragraph for
   short posts.

2. Short post with a link: fetch the linked page's Open Graph title,
   description, and image at publish time and add a card to
   `_data/link_cards.yml` under the post's slug (a list; a short post
   with two links gets two cards — verify both render). If the fetch
   fails, skip the card; the plain link in the body is the fallback.
   Long posts never get link cards; their links stay plain.

3. Pinned post: add `pinned: true` and `pinned_until: YYYY-MM-DD` to
   the front matter. It sits above the home listing; pagination maths
   is in `_plugins/generators.rb`. The Markdown home page ignores pins.
   Optional `pinned_from: YYYY-MM-DD` delays the pin: before that
   date the post lists in normal date order with no pill; the
   scheduled rebuild pins it when the date arrives (Dec 12, 2026).

3a. Scheduled post: date it in the future and push as usual. Jekyll
   holds it from the HTML side; the Markdown builder holds it too
   (future-date filter, Dec 12, 2026). The workflow rebuilds every
   15 minutes on a schedule trigger, so the post publishes itself
   within 15 minutes of its date/time (Eastern offset in the front
   matter is honored). Approval taps happen at queue time only.
   Pin expiry and pin start also take effect on scheduled rebuilds.

4. Push to `main` in batches of a handful of files (connector push
   size limit), each batch its own approval card. Commit the matching
   source record to the builder repo
   (`sean-reiser-markdown-blog-builder`) at the same time, without
   waiting to be told: post source in its `posts/`, entry in its
   `posts.json`, and any `_tools/` changes mirrored to its root.

5. Verify live after the deploy: home listing, the new post page, its
   `.md` twin, both feeds, archives. When the 11th post published,
   page 2 appeared for the first time — that check is done; the next
   pagination milestone is page 3 at the 21st post.

## Versioning (decided Dec 14, 2026)

The footer version comes from `site_version` in `_config.yml`.
Increment the minor version for each code release (V 11.1, V 11.2,
and so on), not for content-only pushes. A combined code change
that touches both repositories increments once.

## Meta descriptions (decided Dec 12, 2026)

- Short posts (notes): automatic, no prompt. First paragraph only,
  never into the second; a short first paragraph stands whole, a long
  one is cut at the last sentence ending within 200 characters
  (`meta_description` filter in `_plugins/filters.rb`).
- Long posts (articles): ORAC auto-generates a summary under the
  limit from the piece at save time, alongside the tags prompt, and
  Seán edits/approves it before it is stored as the post's
  `description`. Rationale: an article's meaning may be buried deeper
  in the piece than its first paragraph. Not built yet — template
  change needed so a stored `description` wins over the excerpt rule
  for long posts. Until then, long posts use the excerpt rule too.

## RSS notes

- Titleless items are valid RSS: the spec requires a title OR a
  description on an item, not both (Seán, Dec 12, 2026). Our notes
  carry full text in the feed, so the description side is covered.
  Do not block or "fix" a future titleless design on RSS grounds.
  Internal note titles currently exist for sidebar/archives
  listings, share-card titles, Share button accessible names, and
  readable permalinks — design choices, not RSS requirements.

## Editing static pages

`about.md`, `contact.md`, `ai-disclosure.md`, and `404.html` are the
sources; their Markdown twins are generated from the same bodies.
Sidebar bio and menu live in `_includes/sidebar.html` and
`_includes/header.html`. The Markdown footer is `_tools/footer.md`;
editing it updates every Markdown page on the next build.

## Topic pages

Topic pages are generated from tags, never hand-edited (decided
Dec 12, 2026, first instance: smart glasses). Each tag listed in
`topic_pages` in `_config.yml` gets a page at
`/topics/<slug>.html` with its Markdown twin at
`/topics/<slug>.md`, listing every post carrying that tag, newest
first, in the archives listing style (long posts by title, short
posts by date and topic label). No hardcoded post list and no
hand-written intro, so a future post with the tag appears
automatically. This is the standard design for all topic pages;
enabling another topic is adding its tag to the config list, not
new code. The HTML side is `TopicsGenerator` in
`_plugins/generators.rb` with `_layouts/topic.html`; the Markdown
twin comes from `render_topics` in `_tools/build_markdown.py`,
which reads the same config list. Topics has not officially
returned and the minimum-posts rule for a tag to surface is still
undecided, so only hand-picked tags are enabled for now.

## Launch (associating seanreiser.com)

1. Change `url:` in `_config.yml` to `https://seanreiser.com`
   (`share_base` already points there). Feeds, sharing cards,
   discovery tags, BonBon links, and the Markdown footer follow.
2. Reset Reboot's `pinned_until` to launch + 7 days.
3. Cloudflare: connect the connector, verify DNS-write and
   cache-purge permission with read-only checks first, then point
   DNS at GitHub Pages. SSL mode Full, not Flexible; certificate
   provisioning may want DNS-only until the cert issues, then proxy.
   If proxied, add a cache purge to the publish routine.
4. Remind Seán about the possible BonBon issue (meta-tag convention
   for Markdown twins; comment on issue 6 or reference it, do not
   file a duplicate). Filing needs his go-ahead on exact text.
5. Two to three days after launch: remind Seán about the held
   "Kept Honest" note (draft in
   `hidden_files/queued-kept-honest-post.md`, blog + Facebook
   versions, correction "which of course it did" applied). He wants
   it posted then; publishing needs his approval taps. Set the
   reminder when the launch date is known.

## Cross-linking rule (Dec 17, 2026)

When posting a new tip, check earlier tips for appropriate hyperlink opportunities in both directions: places in the new tip that should link back to earlier tips, and places in earlier tips that preview a concept the new tip now covers. Alert Seán to the candidates so they can be included on the fly, in the same push where possible. Never link to a future-dated post before it is verified live.

## Menu rule (Dec 17, 2026)

The menu must never wrap to a second line. When adding menu items, verify the full menu fits on one line at every width above the 768px hamburger breakpoint; if it would wrap, shorten labels or move the breakpoint before shipping.
Menu space lever (Dec 17, 2026): if the menu ever needs a little room, drop "Information" and make the item just "Contact" before touching sizes or breakpoint.
Menu space lever 2 (Dec 18, 2026): Archives can leave the menu if width demands; it is duplicated in the sidebar Archives block on blog pages. Dropping it frees room for functionality beyond the blog, e.g. a portfolio alongside a résumé.
