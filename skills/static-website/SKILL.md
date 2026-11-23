---
name: static-website
description: >
  Build a complete, launch-ready static website in plain HTML, CSS, and
  vanilla JS: head and meta tags, favicons and web app manifest, Open Graph
  and X cards, JSON-LD structured data, robots.txt with an AI crawler policy,
  sitemap.xml, llms.txt, humans.txt, security.txt, 404 page, accessibility
  (WCAG 2.2 AA), Core Web Vitals performance, security headers, privacy and
  legal pages, analytics, and the extras a blog, product, or landing page
  needs. Use when the user asks to create, build, scaffold, finish, audit,
  or launch a static site, landing page, product page, blog, portfolio, or
  docs site, asks what a site needs to be "complete", or runs
  /static-website.
metadata:
  short-description: "Complete static sites in plain HTML, CSS, and JS"
---

# /static-website: Build a complete static site

Build a complete static site in plain HTML, CSS, and JS, with every file search, social, and AI tools expect.

The goal is a site that is done on day one. Search engines, social cards,
AI assistants, screen readers, and slow phones all get what they need,
and the user never has to say "you forgot the favicon".

Load these before writing files:

| File                      | Use it for                                                |
|---------------------------|-----------------------------------------------------------|
| `references/checklist.md` | Every item, why it matters, and required or not per type  |
| `references/templates.md` | Copy-ready head block, manifest, robots, nginx, JSON-LD   |
| `references/sources.md`   | Primary sources behind each claim, for audits and updates |

## Tech rule

Default to hand-written HTML, CSS, and vanilla JS (ES modules loaded with
`<script type="module">`). No Node, npm, React, Vue, Svelte, Next, Astro,
Tailwind build, or bundler unless absolutely necessary. The site must
work as plain files served by any web server, and open correctly from
`python3 -m http.server`.

- One stylesheet (or a few) with CSS custom properties for the theme.
  Native CSS nesting, `:has()`, container queries, and `@layer` cover what
  preprocessors used to.
- JS is progressive enhancement. Content, navigation, and forms work with
  JS off.
- No CDN-only critical dependency. Fonts, CSS, and scripts the page needs
  to render are self-hosted. A third-party embed (checkout overlay, video)
  may load from its vendor, but the page still reads without it.
- One layout that fits: plain files in `website/`, nginx in Docker,
  cookie-free analytics, and an email list. UI pieces can be vanilla JS
  with no build step. Who builds the image is `patterns/app-layout.md`.
  A lone site with
  no Java is Coolify Nixpacks. A site that shares the repo with a service,
  a UI, or any Java native part is one more image in that repo's
  Woodpecker pipeline. Keep the output generic so any static host works.

A tool is justified only for a narrow job, and then pick the smallest one:

| Need                                          | Smallest acceptable tool                            |
|-----------------------------------------------|-----------------------------------------------------|
| Dozens to hundreds of Markdown posts          | A tiny static generator or a short Python script    |
| Resize and convert images to AVIF and WebP    | A build-time script with `cwebp`, `avifenc`, `vips` |
| Pre-compress assets for nginx `gzip_static`   | `gzip -k` and `brotli -k` in the Makefile           |
| Shared header and footer across many pages    | A small include script, or nginx SSI                |
| Feed and sitemap generated from post metadata | The same script that renders posts                  |

Interactive app behavior (accounts, carts with state, dashboards) is not a
static site. Say so and stop before inventing a framework. That UI belongs
in `ui/`, with its service in `service/`. The static site stays in `website/`
in that same repo. See `patterns/app-layout.md`.

## Site types

Every site gets the core set in the checklist. Each type adds:

| Type                 | Adds on top of the core set                                                                     |
|----------------------|-------------------------------------------------------------------------------------------------|
| Promote / landing    | One clear call to action, email capture, Organization or SoftwareApplication JSON-LD, press kit |
| Sell / product       | Pricing, payment link checkout, Product and Offer JSON-LD, terms, refund policy, contact        |
| Blog                 | RSS or Atom feed with autodiscovery, BlogPosting JSON-LD, author page, dates, tags, archive     |
| Portfolio / personal | Person JSON-LD with `sameAs`, project pages, contact, rel=me links, optional webmentions        |
| Docs                 | `llms-full.txt`, Markdown twins of pages, BreadcrumbList, search, versioned headings            |

A site can be more than one type. Union the extras.

## Workflow

1. Ask only for facts you cannot infer. One short message, all at once:
   site name, domain, one-line pitch, audience, site type, brand colors and
   logo (or "make one"), and the contact email for security and privacy.
   For selling, also the payment provider and refund window. Offer the
   default AI crawler policy (allow all) and let the user flip it.
2. Write the content first: page list, headings, real copy. A complete site
   with placeholder copy is not complete. Mark any gap `TODO(owner):` and
   list it in the final report.
3. Scaffold the file tree from `references/templates.md`. Fill every
   placeholder. Generate icons from the logo (SVG first, then rasters).
4. Wire the head block on every page. Each page gets its own title,
   description, canonical, and OG tags.
5. Add the type extras from the matrix above.
6. Add hosting config: nginx snippet (or the host's headers file), cache
   rules, compression, real 404 status.
7. Run the check (`make check` from the templates) and fix every failure.
8. Walk the definition of done below. Report what shipped, every
   `TODO(owner):`, and the post-launch steps the user must do by hand
   (Search Console and Bing verification, sitemap submit, DNS, HSTS).

## Definition of done

Do not say the site is finished until every line passes:

- [ ] Every page: `<!doctype html>`, `lang`, charset, viewport, unique `<title>`, unique meta description, absolute canonical
- [ ] No `<meta name="keywords">` (Google ignores it). Keywords live in titles, headings, and copy
- [ ] Icons: `favicon.ico`, `icon.svg`, `apple-touch-icon.png` (180), manifest icons 192, 512, and maskable 512
- [ ] `site.webmanifest` linked, with `name`, `short_name`, `start_url`, `display`, colors, icons
- [ ] Open Graph and X card tags on every page, with a 1200x630 image under 5 MB and alt text
- [ ] JSON-LD: WebSite and Organization or Person on home; type-specific markup on inner pages; it parses and matches visible content
- [ ] `robots.txt` with `Sitemap:` line and a commented AI crawler section; `sitemap.xml` lists every canonical URL
- [ ] `llms.txt` at the root (H1, blockquote summary, link sections)
- [ ] `/.well-known/security.txt` with `Contact` and `Expires` under one year out; `humans.txt` if the user wants credit
- [ ] Custom `404.html` served with a real 404 status
- [ ] Accessibility: skip link, landmarks, one `h1`, alt text, labels, visible focus, 4.5:1 contrast, 24px targets, reduced motion respected
- [ ] Performance: images sized with `width` and `height`, AVIF or WebP, `srcset`, lazy below the fold, LCP image not lazy, fonts self-hosted with `font-display: swap`
- [ ] Security headers set once (nginx or Traefik): CSP, HSTS, Referrer-Policy, Permissions-Policy, X-Content-Type-Options, frame-ancestors
- [ ] Privacy policy page; cookie banner only if non-essential cookies exist (umami needs none)
- [ ] Selling: terms, refund policy, business identity and contact, prices with currency
- [ ] Blog: feed valid and linked, every post dated with an author
- [ ] Site works with JS disabled and from plain files; no 404s in the link check
- [ ] No U+2014 or U+2013 dashes in copy, JSON-LD, or `llms.txt`
- [ ] Public files live in `website/`. A lone site with no Java is Coolify Nixpacks. A site in a multi-part repo, or any repo with a Java native image, is a Woodpecker image. See `patterns/app-layout.md`
