# Static website templates

Copy, then replace every `{{PLACEHOLDER}}`. Nothing here needs Node or a
build step. Paths assume this tree:

```text
website/                   public root, served as is
  index.html
  404.html
  50x.html
  privacy/index.html
  terms/index.html         selling sites
  blog/index.html          blog sites
  blog/{{slug}}/index.html
  feed.xml                 blog sites
  robots.txt
  sitemap.xml
  llms.txt
  llms-full.txt            docs sites, optional elsewhere
  humans.txt
  favicon.ico              32x32 (may also hold 16x16)
  icon.svg
  apple-touch-icon.png     180x180, opaque background
  icon-192.png
  icon-512.png
  icon-maskable-512.png    logo inside the center 80%
  site.webmanifest
  og.png                   1200x630, default share image
  .well-known/security.txt
  assets/css/site.css
  assets/js/site.js
  assets/fonts/*.woff2
  assets/img/
nginx.conf
Dockerfile
Makefile
scripts/check_site.py
```

The directory name is `website/`, in the same repo as `service/` and `ui/` when those exist. It is its own image. A lone site with no Java is built by Coolify with Nixpacks, so it may have no Dockerfile. If the site shares a repo with another artifact, or the repo has a Java native image, Woodpecker builds this image too. See `patterns/app-layout.md`. Every compose service sets `pull_policy: always`.

Placeholders used below:

| Placeholder       | Example                                     |
|-------------------|---------------------------------------------|
| `{{SITE_NAME}}`   | `Acme Notes`                                |
| `{{ORIGIN}}`      | `https://acmenotes.com` (no trailing slash) |
| `{{DOMAIN}}`      | `acmenotes.com`                             |
| `{{PAGE_PATH}}`   | `/pricing/`                                 |
| `{{PAGE_TITLE}}`  | `Pricing`                                   |
| `{{DESCRIPTION}}` | One or two sentences, about 150 characters  |
| `{{PITCH}}`       | The one-line pitch                          |
| `{{BRAND}}`       | Brand color, `#1f6feb`                      |
| `{{BG_LIGHT}}`    | Light background, `#ffffff`                 |
| `{{BG_DARK}}`     | Dark background, `#0d1117`                  |
| `{{LOCALE}}`      | `en_US` for OG, `en` for `lang`             |
| `{{X_HANDLE}}`    | `@acmenotes`                                |
| `{{CONTACT}}`     | `security@acmenotes.com`                    |
| `{{UMAMI_HOST}}`  | `https://stats.example.com`                 |
| `{{UMAMI_ID}}`    | Website UUID from umami                     |
| `{{LISTMONK}}`    | `https://lists.example.com`                 |
| `{{LIST_UUID}}`   | Public list UUID from listmonk              |
| `{{DATE}}`        | ISO date, `2026-10-09`                      |

Other placeholders (`{{OWNER}}`, `{{SHORT_NAME}}`, `{{slug}}`) name themselves.

## Full `<head>` block

Order matters a little: charset first, then viewport, title, and the
rest. Every page gets its own title, description, canonical, and OG URL.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{{PAGE_TITLE}} | {{SITE_NAME}}</title>
  <meta name="description" content="{{DESCRIPTION}}">
  <link rel="canonical" href="{{ORIGIN}}{{PAGE_PATH}}">

  <!-- Theme -->
  <meta name="color-scheme" content="light dark">
  <meta name="theme-color" content="{{BG_LIGHT}}" media="(prefers-color-scheme: light)">
  <meta name="theme-color" content="{{BG_DARK}}" media="(prefers-color-scheme: dark)">

  <!-- Icons and manifest -->
  <link rel="icon" href="/favicon.ico" sizes="32x32">
  <link rel="icon" href="/icon.svg" type="image/svg+xml">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png">
  <link rel="manifest" href="/site.webmanifest">

  <!-- Open Graph -->
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="{{SITE_NAME}}">
  <meta property="og:locale" content="{{LOCALE}}">
  <meta property="og:title" content="{{PAGE_TITLE}}">
  <meta property="og:description" content="{{DESCRIPTION}}">
  <meta property="og:url" content="{{ORIGIN}}{{PAGE_PATH}}">
  <meta property="og:image" content="{{ORIGIN}}/og.png">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta property="og:image:alt" content="{{SITE_NAME}}: {{PITCH}}">

  <!-- X falls back to og:title, og:description, og:image -->
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:site" content="{{X_HANDLE}}">

  <!-- Blog sites: feed autodiscovery on every page -->
  <link rel="alternate" type="application/rss+xml" title="{{SITE_NAME}}" href="{{ORIGIN}}/feed.xml">

  <!-- Fonts and CSS: self-hosted, preload only the one or two fonts above the fold -->
  <link rel="preload" href="/assets/fonts/inter-var.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="stylesheet" href="/assets/css/site.css">

  <!-- JS: modules are deferred by default -->
  <script type="module" src="/assets/js/site.js"></script>

  <!-- Analytics: cookieless umami, list the host in the CSP -->
  <script defer src="{{UMAMI_HOST}}/script.js" data-website-id="{{UMAMI_ID}}" data-domains="{{DOMAIN}}"></script>

  <!-- Structured data: see the JSON-LD section -->
  <script type="application/ld+json">
  { "@context": "https://schema.org", "@type": "WebSite", "name": "{{SITE_NAME}}", "url": "{{ORIGIN}}/" }
  </script>
</head>
```

Blog posts add these and switch `og:type`:

```html
  <meta property="og:type" content="article">
  <meta property="article:published_time" content="{{DATE}}T09:00:00-05:00">
  <meta property="article:modified_time" content="{{DATE}}T09:00:00-05:00">
  <meta property="article:author" content="{{ORIGIN}}/about/">
  <meta name="author" content="{{AUTHOR}}">
```

Pages that must stay out of search (thank-you, checkout success, drafts):

```html
  <meta name="robots" content="noindex">
```

Do not add `<meta name="keywords">`. Google ignores it.

Translated sites: every language version lists every version, itself
included, plus a fallback.

```html
  <link rel="alternate" hreflang="en" href="{{ORIGIN}}/en/">
  <link rel="alternate" hreflang="de" href="{{ORIGIN}}/de/">
  <link rel="alternate" hreflang="x-default" href="{{ORIGIN}}/en/">
```

## Body skeleton

```html
<body>
  <a class="skip-link" href="#main">Skip to content</a>
  <header>
    <a href="/" aria-label="{{SITE_NAME}} home"><img src="/icon.svg" alt="" width="32" height="32"> {{SITE_NAME}}</a>
    <nav aria-label="Main">
      <ul>
        <li><a href="/" aria-current="page">Home</a></li>
        <li><a href="/pricing/">Pricing</a></li>
        <li><a href="/blog/">Blog</a></li>
      </ul>
    </nav>
  </header>
  <main id="main">
    <h1>{{PITCH}}</h1>
    <picture>
      <source srcset="/assets/img/hero-800.avif 800w, /assets/img/hero-1600.avif 1600w" type="image/avif" sizes="(min-width: 60rem) 60rem, 100vw">
      <source srcset="/assets/img/hero-800.webp 800w, /assets/img/hero-1600.webp 1600w" type="image/webp" sizes="(min-width: 60rem) 60rem, 100vw">
      <img src="/assets/img/hero-1600.jpg" alt="{{HERO_ALT}}" width="1600" height="900" fetchpriority="high">
    </picture>
    <!-- Images below the fold: loading="lazy" decoding="async" -->
  </main>
  <footer>
    <p>&copy; 2026 {{SITE_NAME}}. <a href="/privacy/">Privacy</a> <a href="/terms/">Terms</a> <a href="mailto:{{CONTACT}}">Contact</a></p>
  </footer>
</body>
</html>
```

## Base CSS (accessibility and theme)

```css
@font-face {
  font-family: "Inter";
  src: url("/assets/fonts/inter-var.woff2") format("woff2");
  font-weight: 100 900;
  font-display: swap;
}
:root {
  color-scheme: light dark;
  --bg: {{BG_LIGHT}};
  --fg: #1a1a1a;
  --brand: {{BRAND}};
  font-family: "Inter", system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
}
@media (prefers-color-scheme: dark) {
  :root { --bg: {{BG_DARK}}; --fg: #e6e6e6; }
}
body { background: var(--bg); color: var(--fg); line-height: 1.6; margin: 0; }
main { max-width: 70ch; margin-inline: auto; padding-inline: 1rem; }
img, video { max-width: 100%; height: auto; }
.skip-link { position: absolute; left: -999px; }
.skip-link:focus { left: 1rem; top: 1rem; z-index: 10; background: var(--bg); padding: .5rem 1rem; }
:focus-visible { outline: 3px solid var(--brand); outline-offset: 2px; }
a, button, input, select { min-height: 24px; min-width: 24px; }
html { scroll-padding-top: 5rem; } /* keeps focused targets clear of a sticky header */
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation-duration: .01ms !important; animation-iteration-count: 1 !important; transition-duration: .01ms !important; scroll-behavior: auto !important; }
}
@media print {
  header nav, footer, .skip-link, form { display: none; }
  body { background: #fff; color: #000; }
  main a[href^="http"]::after { content: " (" attr(href) ")"; font-size: .9em; }
}
```

Check `--fg` on `--bg` and `--brand` on both for 4.5:1 (text) and 3:1
(focus ring, borders) before shipping.

## `site.webmanifest`

```json
{
  "name": "{{SITE_NAME}}",
  "short_name": "{{SHORT_NAME}}",
  "description": "{{DESCRIPTION}}",
  "start_url": "/",
  "scope": "/",
  "display": "standalone",
  "background_color": "{{BG_LIGHT}}",
  "theme_color": "{{BRAND}}",
  "icons": [
    { "src": "/icon-192.png", "sizes": "192x192", "type": "image/png" },
    { "src": "/icon-512.png", "sizes": "512x512", "type": "image/png" },
    { "src": "/icon-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ]
}
```

Icon generation from one SVG with no Node (ImageMagick or rsvg-convert):

```sh
rsvg-convert -w 180 -h 180 -b "{{BG_LIGHT}}" icon.svg > apple-touch-icon.png
rsvg-convert -w 192 -h 192 icon.svg > icon-192.png
rsvg-convert -w 512 -h 512 icon.svg > icon-512.png
magick icon-512.png -resize 80% -gravity center -background "{{BRAND}}" -extent 512x512 icon-maskable-512.png
magick icon.svg -define icon:auto-resize=32,16 favicon.ico
```

`icon.svg` can follow the color scheme by itself:

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <style>path { fill: #1a1a1a; } @media (prefers-color-scheme: dark) { path { fill: #ffffff; } }</style>
  <path d="M4 4h24v24H4z"/>
</svg>
```

## `robots.txt`

```text
# robots.txt for {{ORIGIN}} (RFC 9309)
# Default policy: everything public may be crawled.

User-agent: *
Allow: /

# AI crawler policy
# Default here: ALLOW. A promoted or sold product wants to be found and
# recommended by AI assistants. To opt out of model training while
# staying visible in AI search answers, uncomment the training block.
#
# Training crawlers (data collected to train models):
#   GPTBot             OpenAI
#   ClaudeBot          Anthropic
#   Google-Extended    Google Gemini training and grounding (token only, no separate crawler; Search is unaffected)
#   Applebot-Extended  Apple model training (token only; Applebot still crawls for Siri and Spotlight)
#   CCBot              Common Crawl, a dataset many models train on
#   meta-externalagent Meta AI training
#
# User-agent: GPTBot
# User-agent: ClaudeBot
# User-agent: Google-Extended
# User-agent: Applebot-Extended
# User-agent: CCBot
# User-agent: meta-externalagent
# Disallow: /
#
# AI search and answer crawlers (cite and link to the site; keep allowed
# unless the owner wants out of AI search entirely):
#   OAI-SearchBot      ChatGPT search
#   Claude-SearchBot   Claude search
#   PerplexityBot      Perplexity search
#
# User-triggered fetchers (a person asked an assistant to open a page;
# these may not follow robots.txt): ChatGPT-User, Claude-User, Perplexity-User.
#
# Never block link preview bots, or shared links lose their cards:
#   facebookexternalhit, Twitterbot, LinkedInBot, Slackbot, Discordbot

Sitemap: {{ORIGIN}}/sitemap.xml
```

Do not use robots.txt to hide pages from search. A blocked page can still
be indexed from links. Use `noindex` on a crawlable page instead.

## `sitemap.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>{{ORIGIN}}/</loc>
    <lastmod>{{DATE}}</lastmod>
  </url>
  <url>
    <loc>{{ORIGIN}}/pricing/</loc>
    <lastmod>{{DATE}}</lastmod>
  </url>
</urlset>
```

Only canonical, indexable, 200 URLs. Google ignores `priority` and
`changefreq`, so leave them out. `lastmod` changes only when the content does.

## `llms.txt` (llmstxt.org)

Required: the H1. Then a blockquote summary, optional prose, and H2
sections of Markdown links with a short note each. A section named
`Optional` holds links a tool may skip when context is short.

```markdown
# {{SITE_NAME}}

> {{PITCH}} {{DESCRIPTION}}

{{SITE_NAME}} is made by {{OWNER}}. Prices are in USD. Support answers within one business day at {{SUPPORT_EMAIL}}.

## Product

- [Features]({{ORIGIN}}/features/): What it does and who it is for
- [Pricing]({{ORIGIN}}/pricing/): Plans, limits, and refund policy

## Docs

- [Getting started]({{ORIGIN}}/docs/start.md): Install and first run
- [FAQ]({{ORIGIN}}/faq/): Common questions

## Optional

- [Blog]({{ORIGIN}}/blog/): Release notes and articles
- [Press kit]({{ORIGIN}}/press/): Logos and boilerplate
```

## `llms-full.txt`

Not in the llmstxt.org spec. It is a convention from docs platforms: the
whole site as one Markdown file. Same header as `llms.txt`, then every
page in full, in reading order.

```markdown
# {{SITE_NAME}}

> {{PITCH}}

## Features

Source: {{ORIGIN}}/features/

{{Full page text as Markdown}}

## Pricing

Source: {{ORIGIN}}/pricing/

{{Full page text as Markdown}}
```

Regenerate both files whenever pages change (the Makefile can do it).

## `humans.txt`

```text
/* TEAM */
Owner: {{OWNER}}
Contact: {{CONTACT}}
Site: {{ORIGIN}}
From: {{CITY}}, {{COUNTRY}}

/* SITE */
Last update: {{DATE}}
Language: English
Standards: HTML, CSS, JavaScript (ES modules)
Components: vanilla CSS
Software: nginx, Docker, Traefik, umami, listmonk
```

Link it from the head if wanted: `<link rel="author" href="/humans.txt">`.

## `.well-known/security.txt` (RFC 9116)

`Contact` and `Expires` are required. Keep `Expires` less than a year out.

```text
Contact: mailto:{{CONTACT}}
Expires: {{NEXT_YEAR_DATE}}T00:00:00.000Z
Preferred-Languages: en
Canonical: {{ORIGIN}}/.well-known/security.txt
Policy: {{ORIGIN}}/security/
```

## `404.html`

nginx serves this with a real 404 status (see the nginx config). Root
relative links, so it works at any depth.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Page not found | {{SITE_NAME}}</title>
  <meta name="robots" content="noindex">
  <link rel="icon" href="/icon.svg" type="image/svg+xml">
  <link rel="stylesheet" href="/assets/css/site.css">
</head>
<body>
  <a class="skip-link" href="#main">Skip to content</a>
  <main id="main">
    <h1>Page not found</h1>
    <p>That page moved or never existed. Try one of these:</p>
    <ul>
      <li><a href="/">Home</a></li>
      <li><a href="/blog/">Blog</a></li>
      <li><a href="mailto:{{CONTACT}}">Tell us about the broken link</a></li>
    </ul>
  </main>
</body>
</html>
```

`50x.html` is the same page with "Something broke on our side. Try again
in a minute." and no links that depend on the server.

## JSON-LD examples

Validate every block in the Rich Results Test and validator.schema.org.
Every value must match what the page shows.

Home page, any business or product site (one `@graph`, linked by `@id`):

```json
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "WebSite",
      "@id": "{{ORIGIN}}/#website",
      "name": "{{SITE_NAME}}",
      "alternateName": "{{SHORT_NAME}}",
      "url": "{{ORIGIN}}/",
      "publisher": { "@id": "{{ORIGIN}}/#org" }
    },
    {
      "@type": "Organization",
      "@id": "{{ORIGIN}}/#org",
      "name": "{{SITE_NAME}}",
      "url": "{{ORIGIN}}/",
      "logo": "{{ORIGIN}}/icon-512.png",
      "email": "{{CONTACT}}",
      "sameAs": ["https://x.com/{{X_USER}}", "https://github.com/{{GH_USER}}"]
    }
  ]
}
```

Personal or portfolio home page:

```json
{
  "@context": "https://schema.org",
  "@type": "Person",
  "@id": "{{ORIGIN}}/#me",
  "name": "{{OWNER}}",
  "url": "{{ORIGIN}}/",
  "image": "{{ORIGIN}}/assets/img/portrait.jpg",
  "jobTitle": "{{JOB_TITLE}}",
  "sameAs": ["https://x.com/{{X_USER}}", "https://github.com/{{GH_USER}}", "https://www.linkedin.com/in/{{LI_USER}}"]
}
```

Product page (physical or digital goods):

```json
{
  "@context": "https://schema.org",
  "@type": "Product",
  "name": "{{PRODUCT}}",
  "description": "{{DESCRIPTION}}",
  "image": ["{{ORIGIN}}/assets/img/product-1200.jpg"],
  "brand": { "@type": "Brand", "name": "{{SITE_NAME}}" },
  "sku": "{{SKU}}",
  "offers": {
    "@type": "Offer",
    "url": "{{ORIGIN}}/pricing/",
    "price": "29.00",
    "priceCurrency": "USD",
    "availability": "https://schema.org/InStock"
  }
}
```

Software or app product. Google shows this rich result only with a real
`aggregateRating` or `review`. Leave rating out if there are no real
ratings. The markup is still valid without it.

```json
{
  "@context": "https://schema.org",
  "@type": "SoftwareApplication",
  "name": "{{PRODUCT}}",
  "operatingSystem": "macOS, Windows, Linux",
  "applicationCategory": "DeveloperApplication",
  "offers": { "@type": "Offer", "price": "0", "priceCurrency": "USD" }
}
```

Blog post:

```json
{
  "@context": "https://schema.org",
  "@type": "BlogPosting",
  "headline": "{{POST_TITLE}}",
  "description": "{{DESCRIPTION}}",
  "image": ["{{ORIGIN}}/blog/{{slug}}/og.png"],
  "datePublished": "{{DATE}}T09:00:00-05:00",
  "dateModified": "{{DATE}}T09:00:00-05:00",
  "author": { "@type": "Person", "name": "{{OWNER}}", "url": "{{ORIGIN}}/about/" },
  "publisher": { "@id": "{{ORIGIN}}/#org" },
  "mainEntityOfPage": "{{ORIGIN}}/blog/{{slug}}/"
}
```

Breadcrumbs on an inner page (the last item may omit `item`):

```json
{
  "@context": "https://schema.org",
  "@type": "BreadcrumbList",
  "itemListElement": [
    { "@type": "ListItem", "position": 1, "name": "Blog", "item": "{{ORIGIN}}/blog/" },
    { "@type": "ListItem", "position": 2, "name": "{{POST_TITLE}}" }
  ]
}
```

FAQ. Google stopped showing FAQ rich results on May 7, 2026. Use this
only for a real FAQ that is visible on the page, for other consumers of
schema.org. Expect no Google rich result.

```json
{
  "@context": "https://schema.org",
  "@type": "FAQPage",
  "mainEntity": [
    {
      "@type": "Question",
      "name": "Can I get a refund?",
      "acceptedAnswer": { "@type": "Answer", "text": "Yes. Within 14 days, no questions asked." }
    }
  ]
}
```

## RSS feed skeleton (`feed.xml`)

RSS 2.0 with the Atom self link most validators expect. Escape HTML in
`description` or wrap it in CDATA. Dates are RFC 822.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
  <channel>
    <title>{{SITE_NAME}}</title>
    <link>{{ORIGIN}}/blog/</link>
    <description>{{DESCRIPTION}}</description>
    <language>en</language>
    <lastBuildDate>Fri, 09 Oct 2026 09:00:00 -0500</lastBuildDate>
    <atom:link href="{{ORIGIN}}/feed.xml" rel="self" type="application/rss+xml"/>
    <item>
      <title>{{POST_TITLE}}</title>
      <link>{{ORIGIN}}/blog/{{slug}}/</link>
      <guid isPermaLink="true">{{ORIGIN}}/blog/{{slug}}/</guid>
      <pubDate>Fri, 09 Oct 2026 09:00:00 -0500</pubDate>
      <description><![CDATA[<p>{{POST_SUMMARY_OR_FULL_HTML}}</p>]]></description>
    </item>
  </channel>
</rss>
```

Atom (RFC 4287) works just as well. Pick one and link it with
`type="application/atom+xml"` instead.

## Email capture (listmonk, no JS needed)

The form posts straight to listmonk's public form endpoint. `nonce` is
listmonk's honeypot: humans leave it empty, bots fill it and get
rejected. `next` redirects only if the exact URL is in listmonk's
trusted URLs setting. Add `{{LISTMONK}}` to the CSP `form-action`.

```html
<form method="post" action="{{LISTMONK}}/subscription/form">
  <input type="hidden" name="nonce" value="">
  <input type="hidden" name="l" value="{{LIST_UUID}}">
  <input type="hidden" name="next" value="{{ORIGIN}}/thanks/">
  <label for="email">Email</label>
  <input id="email" type="email" name="email" required autocomplete="email">
  <label for="name">Name (optional)</label>
  <input id="name" type="text" name="name" autocomplete="name">
  <button type="submit" data-umami-event="signup">Get updates</button>
  <p>One email a month. Unsubscribe any time. <a href="/privacy/">Privacy</a></p>
</form>
```

Turn on double opt-in for the list in listmonk. The `/thanks/` page is
`noindex`.

## Checkout (payment links, no server)

Stripe Payment Links are plain URLs. Set the after-payment redirect to a
`noindex` success page in the Stripe dashboard.

```html
<a class="button" href="https://buy.stripe.com/{{LINK_ID}}" data-umami-event="checkout">Buy for $29</a>
```

Lemon Squeezy (merchant of record, handles sales tax and VAT). Paste the
checkout URL from its "Share" embed code. The link works without JS. The script turns it into an overlay. Add the script
host to `script-src` and `*.lemonsqueezy.com` to `frame-src`.

```html
<a class="lemonsqueezy-button" href="{{LEMON_CHECKOUT_URL}}">Buy for $29</a>
<script src="https://app.lemonsqueezy.com/js/lemon.js" defer></script>
```

## nginx config (`nginx.conf`)

For the stock `nginx:alpine` image behind Traefik. TLS, HTTP to HTTPS,
and www redirects live in Traefik. nginx drops server-level `add_header`
lines in any location that sets its own, so headers live in one snippet
that every such location includes.

`security-headers.conf`:

```nginx
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
add_header Content-Security-Policy "default-src 'self'; script-src 'self' {{UMAMI_HOST}}; connect-src 'self' {{UMAMI_HOST}}; img-src 'self' data:; style-src 'self'; font-src 'self'; form-action 'self' {{LISTMONK}}; frame-ancestors 'none'; base-uri 'self'; object-src 'none'; upgrade-insecure-requests" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
add_header Permissions-Policy "camera=(), microphone=(), geolocation=(), payment=(), usb=()" always;
add_header X-Frame-Options "DENY" always;
add_header Cross-Origin-Opener-Policy "same-origin" always;
```

JSON-LD blocks are data, not executed script, so the CSP does not need
`'unsafe-inline'` for them. Any other inline `<script>` or `style=""`
breaks under this policy. Move it to a file.

`nginx.conf` (copied to `/etc/nginx/conf.d/default.conf`):

```nginx
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    server_tokens off;
    absolute_redirect off;   # behind Traefik, keep redirects relative
    charset utf-8;
    autoindex off;

    # Compression. gzip_static serves foo.css.gz when it exists.
    # The stock image has no Brotli module; let Traefik's compress
    # middleware add br and zstd, or build nginx with ngx_brotli.
    gzip on;
    gzip_static on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/css application/javascript application/json application/manifest+json image/svg+xml text/plain text/xml application/xml application/rss+xml text/markdown;

    include /etc/nginx/snippets/security-headers.conf;

    # Clean URLs: /pricing redirects to /pricing/ when pricing/index.html exists,
    # and /about serves about.html. Link to one form everywhere.
    location / {
        try_files $uri $uri/ $uri.html =404;
        include /etc/nginx/snippets/security-headers.conf;
        add_header Cache-Control "no-cache" always;   # HTML revalidates every time (cheap with ETag)
    }

    # Versioned assets (app.3f9a1c.css or /assets/v12/...): cache for a year.
    location ~* "\.[0-9a-f]{6,}\.(css|js|woff2|avif|webp|png|jpg|svg)$" {
        include /etc/nginx/snippets/security-headers.conf;
        add_header Cache-Control "public, max-age=31536000, immutable" always;
    }

    # Unversioned assets: short cache, then revalidate.
    location ~* \.(css|js|woff2|avif|webp|png|jpg|jpeg|gif|svg|ico)$ {
        include /etc/nginx/snippets/security-headers.conf;
        add_header Cache-Control "public, max-age=3600, must-revalidate" always;
    }

    location = /site.webmanifest {
        types { } default_type application/manifest+json;
        include /etc/nginx/snippets/security-headers.conf;
        add_header Cache-Control "public, max-age=86400" always;
    }

    location ~* \.md$ {
        types { } default_type text/markdown;
        include /etc/nginx/snippets/security-headers.conf;
    }

    location = /feed.xml {
        types { } default_type application/rss+xml;
        include /etc/nginx/snippets/security-headers.conf;
        add_header Cache-Control "public, max-age=3600" always;
    }

    # security.txt and other well-known files stay reachable; other dotfiles do not.
    location ^~ /.well-known/ { try_files $uri =404; }
    location ~ /\. { return 404; }

    error_page 404 /404.html;
    location = /404.html { internal; }
    error_page 500 502 503 504 /50x.html;
    location = /50x.html { internal; }
}
```

`Dockerfile`:

```dockerfile
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY security-headers.conf /etc/nginx/snippets/security-headers.conf
COPY website/ /usr/share/nginx/html/
```

Traefik labels (compose). Headers stay in nginx; Traefik does TLS,
redirects, and Brotli. The service that carries these labels sets
`pull_policy: always`.

```yaml
labels:
  - traefik.enable=true
  - traefik.http.routers.site.rule=Host(`{{DOMAIN}}`) || Host(`www.{{DOMAIN}}`)
  - traefik.http.routers.site.entrypoints=websecure
  - traefik.http.routers.site.tls.certresolver=letsencrypt
  - traefik.http.routers.site.middlewares=site-www,site-compress
  - traefik.http.middlewares.site-www.redirectregex.regex=^https://www\.(.*)
  - traefik.http.middlewares.site-www.redirectregex.replacement=https://$${1}
  - traefik.http.middlewares.site-www.redirectregex.permanent=true
  - traefik.http.middlewares.site-compress.compress.encodings=zstd,br,gzip
  - traefik.http.services.site.loadbalancer.server.port=80
```

Other hosts set the same headers elsewhere: a `_headers` file on
Netlify and Cloudflare Pages, `vercel.json` on Vercel. GitHub Pages
cannot set custom headers; use a `<meta http-equiv="Content-Security-Policy">`
there and accept that HSTS and frame-ancestors are out of reach.

## Makefile `check`

No Node. Python 3 standard library for the site checks. The Nu HTML
Checker (`vnu`, Java) runs if it is installed.

```makefile
SITE := website

.PHONY: help serve check precompress indexnow

help: ## List targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'

serve: ## Preview at http://localhost:8000
	python3 -m http.server 8000 --directory $(SITE)

check: ## Validate HTML, head tags, JSON-LD, links, files, dashes
	python3 scripts/check_site.py $(SITE)
	@if command -v vnu >/dev/null 2>&1; then vnu --skip-non-html --errors-only $(SITE); \
	else echo "vnu not installed, skipped HTML validation (https://validator.github.io/validator/)"; fi

precompress: ## Write .gz (and .br if brotli exists) next to text assets
	find $(SITE) -type f \( -name '*.html' -o -name '*.css' -o -name '*.js' -o -name '*.svg' -o -name '*.xml' -o -name '*.txt' -o -name '*.webmanifest' \) \
	  -exec gzip -kf9 {} \;
	@command -v brotli >/dev/null 2>&1 && find $(SITE) -type f \( -name '*.html' -o -name '*.css' -o -name '*.js' -o -name '*.svg' \) -exec brotli -kf {} \; || true

indexnow: ## Ping IndexNow with every sitemap URL (needs INDEXNOW_KEY and website/$$KEY.txt)
	python3 -c "import json,re,sys,urllib.request as u; s=open('$(SITE)/sitemap.xml').read(); urls=re.findall(r'<loc>(.*?)</loc>',s); host=urls[0].split('/')[2]; d=json.dumps({'host':host,'key':'$(INDEXNOW_KEY)','urlList':urls}).encode(); print(u.urlopen(u.Request('https://api.indexnow.org/indexnow',d,{'Content-Type':'application/json; charset=utf-8'})).status)"
```

`scripts/check_site.py`:

```python
#!/usr/bin/env python3
"""Static site checks with the standard library only. Exit 1 on any failure."""
import json, re, sys, datetime, xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else "website")
errors, titles, descs = [], {}, {}

def err(path, msg):
    errors.append(f"{path}: {msg}")

class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.meta, self.links, self.refs, self.ld, self.h1 = {}, {}, [], [], 0
        self.lang = self.title = None
        self.in_title = self.in_ld = False
        self.imgs, self.ids, self.buf, self.doctype = [], set(), "", False
    def handle_decl(self, decl):
        self.doctype = self.doctype or decl.lower() == "doctype html"
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "id" in a: self.ids.add(a["id"])
        if tag == "html": self.lang = a.get("lang")
        if tag == "title": self.in_title, self.buf = True, ""
        if tag == "h1": self.h1 += 1
        if tag == "meta":
            key = a.get("name") or a.get("property") or ("charset" if "charset" in a else None)
            if key: self.meta[key.lower()] = a.get("content", a.get("charset", ""))
        if tag == "link" and a.get("rel"):
            self.links.setdefault(a["rel"].lower(), a.get("href"))
        if tag == "script" and a.get("type") == "application/ld+json": self.in_ld, self.buf = True, ""
        if tag == "img": self.imgs.append(a)
        for attr in ("href", "src"):
            if a.get(attr): self.refs.append(a[attr])
    def handle_endtag(self, tag):
        if tag == "title" and self.in_title: self.title, self.in_title = self.buf.strip(), False
        if tag == "script" and self.in_ld:
            self.ld.append(self.buf)
            self.in_ld = False
    def handle_data(self, data):
        if self.in_title or self.in_ld: self.buf += data

REQUIRED_META = ["charset", "viewport", "description", "og:title", "og:type", "og:image", "og:url", "twitter:card"]

for f in sorted(root.rglob("*.html")):
    rel = f.relative_to(root)
    p = Page(); p.feed(f.read_text(encoding="utf-8"))
    is_error_page = rel.name in ("404.html", "50x.html")
    if not p.doctype: err(rel, "missing <!doctype html>")
    if not p.lang: err(rel, "missing <html lang>")
    if not p.title: err(rel, "missing <title>")
    if p.h1 != 1: err(rel, f"expected one h1, found {p.h1}")
    if "keywords" in p.meta: err(rel, "remove meta keywords (ignored by Google)")
    if 'href="#main"' not in f.read_text(encoding="utf-8"): err(rel, "missing skip link to #main")
    for img in p.imgs:
        if "alt" not in img: err(rel, f"img without alt: {img.get('src')}")
        if not (img.get("width") and img.get("height")): err(rel, f"img without width/height: {img.get('src')}")
    for block in p.ld:
        try: json.loads(block)
        except ValueError as e: err(rel, f"JSON-LD does not parse: {e}")
    if not is_error_page:
        for key in REQUIRED_META:
            if not p.meta.get(key): err(rel, f"missing meta {key}")
        canon = p.links.get("canonical")
        if not canon or not canon.startswith("https://"): err(rel, "canonical missing or not absolute https")
        if p.meta.get("og:image", "").startswith("/"): err(rel, "og:image must be absolute")
        if not p.ld: err(rel, "no JSON-LD block")
        titles.setdefault(p.title, []).append(str(rel))
        descs.setdefault(p.meta.get("description"), []).append(str(rel))
    for ref in p.refs:
        if ref.startswith(("http:", "https:", "mailto:", "tel:", "data:", "//")) or "{{" in ref: continue
        path = ref.split("#")[0].split("?")[0]
        if not path:
            frag = ref[1:]
            if frag and frag not in p.ids: err(rel, f"anchor #{frag} has no target")
            continue
        target = (root / path.lstrip("/")) if path.startswith("/") else (f.parent / path)
        if not (target.exists() or (target / "index.html").exists() or target.with_suffix(".html").exists()):
            err(rel, f"broken link {ref}")

for label, seen in (("title", titles), ("description", descs)):
    for value, pages in seen.items():
        if value and len(pages) > 1: err(", ".join(pages), f"duplicate {label}: {value!r}")

for need in ["robots.txt", "sitemap.xml", "llms.txt", "favicon.ico", "icon.svg", "apple-touch-icon.png",
             "site.webmanifest", "404.html", ".well-known/security.txt"]:
    if not (root / need).exists(): err(need, "missing")

if (root / "robots.txt").exists() and "Sitemap:" not in (root / "robots.txt").read_text():
    err("robots.txt", "no Sitemap: line")
for xml in ("sitemap.xml", "feed.xml"):
    if (root / xml).exists():
        try: ET.parse(root / xml)
        except ET.ParseError as e: err(xml, f"not well-formed: {e}")
if (root / "site.webmanifest").exists():
    try:
        m = json.loads((root / "site.webmanifest").read_text())
        sizes = {i.get("sizes") for i in m.get("icons", [])}
        for k in ("name", "short_name", "start_url", "display", "icons"):
            if k not in m: err("site.webmanifest", f"missing {k}")
        if not {"192x192", "512x512"} <= sizes: err("site.webmanifest", "needs 192 and 512 icons")
    except ValueError as e: err("site.webmanifest", f"bad JSON: {e}")
if (root / "llms.txt").exists() and not (root / "llms.txt").read_text().startswith("# "):
    err("llms.txt", "must start with an H1")
sec = root / ".well-known/security.txt"
if sec.exists():
    t = sec.read_text()
    if "Contact:" not in t: err(sec.name, "no Contact")
    m = re.search(r"^Expires:\s*(\d{4}-\d{2}-\d{2})", t, re.M)
    if not m: err(sec.name, "no Expires")
    elif datetime.date.fromisoformat(m.group(1)) <= datetime.date.today(): err(sec.name, "Expires is in the past")

for f in root.rglob("*"):
    if f.is_file() and f.suffix in (".html", ".txt", ".xml", ".md", ".json", ".webmanifest", ".css", ".js"):
        text = f.read_text(encoding="utf-8", errors="ignore")
        if "\u2014" in text or "\u2013" in text: err(f.relative_to(root), "contains an em or en dash")
        if "{{" in text: err(f.relative_to(root), "unfilled {{PLACEHOLDER}}")

print("\n".join(errors) if errors else "check: all passed")
sys.exit(1 if errors else 0)
```

After launch, by hand: verify the domain in Google Search Console and
Bing Webmaster Tools (a DNS TXT record covers every subdomain and
protocol), submit `sitemap.xml` in both, and paste a URL into the
Facebook Sharing Debugger and LinkedIn Post Inspector to check cards.
