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

## Editing static pages

`about.md`, `contact.md`, `ai-disclosure.md`, and `404.html` are the
sources; their Markdown twins are generated from the same bodies.
Sidebar bio and menu live in `_includes/sidebar.html` and
`_includes/header.html`. The Markdown footer is `_tools/footer.md`;
editing it updates every Markdown page on the next build.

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
