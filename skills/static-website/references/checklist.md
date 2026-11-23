# Static website checklist

The complete list. Each item says what to ship, why in one line, and
whether it is required per site type. Templates for most items live in
`templates.md`. Sources live in `sources.md`.

Columns: **Lnd** promote or landing, **Sel** sell or product, **Blg** blog,
**Prt** portfolio or personal, **Doc** docs.

| Mark  | Meaning                                       |
|-------|-----------------------------------------------|
| `req` | Required. Not done without it                 |
| `rec` | Recommended. Ship it unless the user opts out |
| `opt` | Optional. Add when it fits                    |
| `n/a` | Does not apply                                |

## 1. Head and meta

| Item                                                                      | Why                                                                           | Lnd | Sel | Blg | Prt | Doc |
|---------------------------------------------------------------------------|-------------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| `<!doctype html>` and `<html lang="en">`                                  | Standards mode; screen readers and translators need the language (WCAG 3.1.1) | req | req | req | req | req |
| `<meta charset="utf-8">` first in head                                    | Must be in the first 1024 bytes or text can garble                            | req | req | req | req | req |
| `<meta name="viewport" content="width=device-width, initial-scale=1">`    | Mobile layout; Google indexes mobile first                                    | req | req | req | req | req |
| Unique `<title>` per page, page then site name                            | The main input for the search title link and the tab label                    | req | req | req | req | req |
| Unique `<meta name="description">` per page                               | Google may use it as the snippet; write a human pitch, not keywords           | req | req | req | req | req |
| Absolute `<link rel="canonical">` on every page                           | Picks one URL among duplicates (www, trailing slash, query strings)           | req | req | req | req | req |
| No `<meta name="keywords">`                                               | Google has ignored it since 2009; it only leaks targeting to rivals           | req | req | req | req | req |
| `<meta name="robots">` only where needed (`noindex` on thank-you, drafts) | Default is index, follow; adding it everywhere is noise                       | rec | req | rec | rec | rec |
| `<meta name="color-scheme" content="light dark">`                         | Browser paints form controls and scrollbars for the active scheme             | rec | rec | rec | rec | rec |
| `<meta name="theme-color">`, one per scheme with `media`                  | Tints the mobile browser UI to the brand                                      | rec | rec | rec | rec | rec |
| `<meta name="author">`                                                    | Byline for readers and tools; free                                            | opt | opt | rec | rec | opt |
| Search Console and Bing verification (DNS TXT preferred, else meta tag)   | Unlocks indexing reports, sitemap submit, and URL inspection                  | rec | req | rec | rec | rec |
| `<link rel="alternate" hreflang>` set, with `x-default`                   | Only when the site has translations; each version lists all others and itself | opt | opt | opt | opt | opt |

## 2. Icons and manifest

| Item                                                                                  | Why                                                                 | Lnd | Sel | Blg | Prt | Doc |
|---------------------------------------------------------------------------------------|---------------------------------------------------------------------|-----|-----|-----|-----|-----|
| `/favicon.ico` at the root (32x32, may hold 16 and 32)                                | Old browsers, feed readers, and tools request it blindly            | req | req | req | req | req |
| `/icon.svg` with `rel="icon" type="image/svg+xml"`                                    | Crisp at every size; can carry its own dark mode with a media query | req | req | req | req | req |
| `/apple-touch-icon.png` 180x180, solid background                                     | iOS home screen and many link preview tools                         | req | req | req | req | req |
| `site.webmanifest` with name, short_name, start_url, display, colors                  | Install prompt, Android home screen, and splash screen              | req | req | req | req | req |
| Manifest icons 192 and 512 PNG                                                        | Android and Chrome install sizes                                    | req | req | req | req | req |
| Maskable 512 icon, logo inside the center 80% safe zone                               | Android crops icons to circles and squircles                        | rec | rec | rec | rec | rec |
| Square favicon larger than 48x48 linked from the home page, not blocked by robots.txt | Google Search favicon rules; a blocked icon is not shown            | req | req | req | req | req |

## 3. Social sharing

| Item                                                                                                    | Why                                                                       | Lnd | Sel | Blg | Prt | Doc |
|---------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| `og:title`, `og:type`, `og:image`, `og:url`                                                             | The four required Open Graph properties                                   | req | req | req | req | req |
| `og:description`, `og:site_name`, `og:locale`                                                           | Fuller cards on Facebook, LinkedIn, Slack, Discord, iMessage              | req | req | req | req | req |
| `og:image` 1200x630 PNG or JPG, absolute HTTPS URL, under 5 MB                                          | The size every major card crops well; X caps images at 5 MB               | req | req | req | req | req |
| `og:image:width`, `og:image:height`, `og:image:alt`                                                     | Cards render on first share without a fetch delay; alt for screen readers | req | req | req | req | req |
| Per-page images for posts and products                                                                  | A share of a post should show that post, not the logo                     | opt | req | rec | rec | opt |
| `twitter:card` = `summary_large_image`                                                                  | X falls back to OG for title, description, image but needs the card type  | req | req | req | req | req |
| `twitter:site` and `twitter:creator`                                                                    | Attribution on X                                                          | opt | opt | rec | rec | opt |
| `article:published_time`, `article:author` on posts                                                     | Dates and bylines in rich cards                                           | n/a | n/a | req | opt | n/a |
| Preview bots not blocked (`facebookexternalhit`, `Twitterbot`, `LinkedInBot`, `Slackbot`, `Discordbot`) | Blocking them in robots.txt kills link previews                           | req | req | req | req | req |
| `rel="me"` links to social profiles                                                                     | Verifies the site on Mastodon and IndieWeb tools                          | opt | opt | rec | rec | opt |

## 4. Structured data (JSON-LD)

| Item                                                                              | Why                                                                                             | Lnd | Sel | Blg | Prt | Doc |
|-----------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| JSON-LD in `<script type="application/ld+json">`                                  | Google's preferred format; easy to keep apart from markup                                       | req | req | req | req | req |
| `WebSite` with `name` and `url` on the home page                                  | Feeds the site name shown in Google results                                                     | req | req | req | req | req |
| `Organization` with `name`, `url`, `logo`, `sameAs`, `contactPoint`               | Logo and knowledge panel signals                                                                | req | req | rec | n/a | rec |
| `Person` with `name`, `url`, `image`, `sameAs`, `jobTitle`                        | Identity for personal sites and authors                                                         | n/a | n/a | rec | req | n/a |
| `Product` with `Offer` (`price`, `priceCurrency`, `availability`, `url`)          | Product snippets with price                                                                     | n/a | req | n/a | n/a | n/a |
| `SoftwareApplication` with `offers` and real `aggregateRating` or `review`        | Rich result needs a rating or review; never fake one                                            | opt | rec | n/a | n/a | opt |
| `BlogPosting` with `headline`, `datePublished`, `dateModified`, `author`, `image` | Article dates, bylines, and images in results                                                   | n/a | n/a | req | opt | n/a |
| `BreadcrumbList` on inner pages                                                   | Breadcrumb trail in results instead of a raw URL                                                | opt | rec | rec | opt | req |
| `FAQPage` only for a real visible FAQ                                             | Google stopped showing FAQ rich results in May 2026; still valid schema.org for other consumers | opt | opt | opt | opt | opt |
| Markup matches visible content, no hidden claims                                  | Mismatched markup earns a manual action                                                         | req | req | req | req | req |
| Validated in Rich Results Test and validator.schema.org                           | Syntax errors silently drop the markup                                                          | req | req | req | req | req |

## 5. Crawling and indexing

| Item                                                                             | Why                                                                            | Lnd | Sel | Blg | Prt | Doc |
|----------------------------------------------------------------------------------|--------------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| `/robots.txt` (RFC 9309) with `Sitemap:` absolute URL                            | Tells every crawler where the map is                                           | req | req | req | req | req |
| Explicit, commented AI crawler section in robots.txt                             | The owner's choice is visible and easy to flip                                 | req | req | req | req | req |
| Do not block CSS, JS, or images in robots.txt                                    | Google renders pages; blocked assets break rendering                           | req | req | req | req | req |
| `/sitemap.xml` with every canonical, indexable URL and real `lastmod`            | Discovery; `lastmod` must reflect real content changes                         | req | req | req | req | req |
| No `noindex` pages and no redirects in the sitemap                               | Contradicting signals waste crawl                                              | req | req | req | req | req |
| One host: redirect `http` to `https` and `www` to apex (or the reverse) with 301 | Consolidates links on one canonical host                                       | req | req | req | req | req |
| Clean URLs (`/pricing/` or `/pricing`) chosen once and used everywhere           | Mixed forms create duplicates                                                  | req | req | req | req | req |
| IndexNow key file and ping on deploy                                             | Bing, Yandex, Seznam, Naver pick up changes in minutes; Google does not use it | opt | rec | rec | opt | opt |
| Submit sitemap in Search Console and Bing Webmaster Tools                        | First crawl happens faster; reports show errors                                | rec | req | rec | rec | rec |

## 6. LLM files

| Item                                                                                   | Why                                                                     | Lnd | Sel | Blg | Prt | Doc |
|----------------------------------------------------------------------------------------|-------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| `/llms.txt` per llmstxt.org: H1 name, blockquote summary, H2 link lists, `## Optional` | A curated, Markdown map for AI tools reading the site at inference time | rec | rec | rec | rec | req |
| `/llms-full.txt` with full page text in one Markdown file                              | A convention from docs platforms, not part of the llmstxt.org spec      | opt | opt | opt | opt | rec |
| Markdown twin of each page at the same URL plus `.md`                                  | The llmstxt.org proposal; lets tools fetch clean text                   | opt | opt | opt | opt | rec |
| Expect no Google ranking effect                                                        | Google Search states it ignores llms.txt; keep it for other tools       | req | req | req | req | req |
| Plain semantic HTML with real text (not text in images)                                | What every AI and search crawler actually reads                         | req | req | req | req | req |

## 7. Content pages

| Item                                                                | Why                                                            | Lnd | Sel | Blg | Prt | Doc |
|---------------------------------------------------------------------|----------------------------------------------------------------|-----|-----|-----|-----|-----|
| Home page with one `h1` and a clear call to action                  | Visitors decide in seconds                                     | req | req | req | req | req |
| About page                                                          | Trust; who is behind the site                                  | rec | req | rec | req | opt |
| Contact page or visible contact email                               | Trust, legal duty when selling, security reports               | req | req | rec | req | rec |
| Privacy policy page                                                 | Legal duty once you collect any personal data, including email | req | req | req | req | rec |
| Terms page                                                          | Required to sell; sets liability limits                        | opt | req | opt | opt | opt |
| Custom `404.html` with search or links home, real 404 status        | A 200 on a missing page is a soft 404                          | req | req | req | req | req |
| `50x.html` static error page                                        | Shown when the upstream or container fails                     | rec | rec | rec | rec | rec |
| `/humans.txt`                                                       | Credits the people; harmless and cheap                         | opt | opt | opt | rec | opt |
| `/.well-known/security.txt` (RFC 9116) with `Contact` and `Expires` | Researchers know where to report a hole                        | req | req | rec | rec | rec |
| Footer with copyright year, contact, privacy link                   | Expected; legal links findable from every page                 | req | req | req | req | req |

## 8. Accessibility (WCAG 2.2 AA)

| Item                                                                        | Why                                                | Lnd | Sel | Blg | Prt | Doc |
|-----------------------------------------------------------------------------|----------------------------------------------------|-----|-----|-----|-----|-----|
| Skip link to `#main` as the first focusable element                         | Keyboard users bypass the nav (2.4.1)              | req | req | req | req | req |
| Landmarks: `header`, `nav`, `main`, `footer`; one `main`                    | Screen reader navigation (1.3.1)                   | req | req | req | req | req |
| One `h1`, headings in order, no skipped levels                              | Document outline (1.3.1, 2.4.6)                    | req | req | req | req | req |
| Alt text on every meaningful image; `alt=""` on decorative                  | Text alternative (1.1.1)                           | req | req | req | req | req |
| Text contrast 4.5:1, large text and UI parts 3:1                            | Readable in sun and for low vision (1.4.3, 1.4.11) | req | req | req | req | req |
| Visible focus style, never `outline: none` alone, not hidden by sticky bars | Keyboard users see where they are (2.4.7, 2.4.11)  | req | req | req | req | req |
| Target size at least 24x24 CSS px                                           | Touch and tremor (2.5.8, new in 2.2)               | req | req | req | req | req |
| Every input has a `<label>`; errors in text, not color alone                | Forms work for everyone (1.3.1, 3.3.1, 1.4.1)      | req | req | req | req | req |
| Link text says where it goes; no bare "click here"                          | Link lists make sense out of context (2.4.4)       | req | req | req | req | req |
| `prefers-reduced-motion` turns off non-essential animation                  | Motion sickness and vestibular disorders (2.3.3)   | req | req | req | req | req |
| Reflow at 320px wide and 200% zoom without loss                             | Small screens and low vision (1.4.4, 1.4.10)       | req | req | req | req | req |
| Captions for video, transcript for audio                                    | Deaf and hard of hearing users (1.2.2)             | opt | rec | rec | rec | opt |
| No autoplaying sound                                                        | Screen reader users lose their voice (1.4.2)       | req | req | req | req | req |
| `aria-current="page"` on the active nav link                                | Announces where the user is                        | rec | rec | rec | rec | rec |

## 9. Performance (Core Web Vitals)

Targets at the 75th percentile: LCP 2.5 s or less, INP 200 ms or less,
CLS 0.1 or less.

| Item                                                                                         | Why                                                                               | Lnd | Sel | Blg | Prt | Doc |
|----------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| `width` and `height` on every `img`, `video`, `iframe`                                       | Reserves space so nothing jumps (CLS)                                             | req | req | req | req | req |
| AVIF or WebP via `<picture>` with JPG or PNG fallback                                        | Far fewer bytes than JPEG or PNG at the same quality                              | req | req | req | req | req |
| `srcset` and `sizes` for content images                                                      | Phones do not download desktop pixels                                             | req | req | req | req | req |
| `loading="lazy"` below the fold only                                                         | Saves bytes; lazy on the hero delays LCP                                          | req | req | req | req | req |
| LCP image eager with `fetchpriority="high"`                                                  | The biggest element arrives first                                                 | req | req | req | req | req |
| Self-hosted WOFF2 fonts, `font-display: swap`, preload one or two                            | No invisible text, no third-party font round trip                                 | req | req | req | req | req |
| Prefer a system font stack when the brand allows                                             | Zero font bytes                                                                   | rec | rec | rec | rec | rec |
| CSS small and in the head; no render-blocking JS (`type="module"` or `defer`)                | First paint does not wait on scripts                                              | req | req | req | req | req |
| Minimal JS, no long tasks on input                                                           | INP stays under 200 ms                                                            | req | req | req | req | req |
| Gzip in nginx (`gzip_static` for pre-compressed files), Brotli or zstd at Traefik `compress` | Text assets shrink several times over; the stock nginx image has no Brotli module | req | req | req | req | req |
| Long cache with fingerprinted asset names; `no-cache` on HTML                                | Repeat visits are instant and deploys still show                                  | req | req | req | req | req |
| HTTP/2 or HTTP/3 at the edge (Traefik does both)                                             | Parallel requests on one connection                                               | rec | rec | rec | rec | rec |
| Lighthouse or PageSpeed Insights pass, field data in Search Console                          | Lab checks before launch, real users after                                        | rec | req | rec | rec | rec |

## 10. Security headers and hosting

| Item                                                                                     | Why                                                                              | Lnd | Sel | Blg | Prt | Doc |
|------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| HTTPS only, valid certificate (Let's Encrypt via Traefik)                                | Required for HSTS, HTTP/2, and user trust                                        | req | req | req | req | req |
| `Strict-Transport-Security: max-age=31536000; includeSubDomains`                         | Stops downgrade attacks; add `preload` only after reading hstspreload.org        | req | req | req | req | req |
| `Content-Security-Policy` starting at `default-src 'self'` with `frame-ancestors 'none'` | Limits XSS damage and clickjacking; list analytics and checkout hosts explicitly | req | req | req | req | req |
| `X-Content-Type-Options: nosniff`                                                        | Blocks MIME sniffing attacks                                                     | req | req | req | req | req |
| `Referrer-Policy: strict-origin-when-cross-origin`                                       | Does not leak full URLs to other sites                                           | req | req | req | req | req |
| `Permissions-Policy` denying camera, microphone, geolocation, and others not used        | Shrinks what an injected script could do                                         | req | req | req | req | req |
| `X-Frame-Options: DENY`                                                                  | Clickjacking cover for old browsers that ignore `frame-ancestors`                | rec | rec | rec | rec | rec |
| `Cross-Origin-Opener-Policy: same-origin`                                                | Isolates the window from cross-origin popups                                     | rec | rec | rec | rec | rec |
| Headers set in one place (nginx or a Traefik middleware, not both)                       | Duplicate headers confuse browsers and audits                                    | req | req | req | req | req |
| `server_tokens off`, no directory listings                                               | Less information for attackers                                                   | req | req | req | req | req |
| No inline scripts or `style` attributes when CSP is strict                               | Keeps CSP free of `'unsafe-inline'`                                              | rec | rec | rec | rec | rec |
| Check on securityheaders.com or Mozilla Observatory                                      | Catches typos in headers                                                         | rec | req | rec | rec | rec |

## 11. Privacy and legal

Not legal advice. Flag every legal page for the owner to review.

| Item                                                                                              | Why                                                                                | Lnd | Sel | Blg | Prt | Doc |
|---------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| Privacy policy: who you are, what you collect, why, how long, processors, rights, contact         | GDPR Articles 13 and 14 and most US state laws                                     | req | req | req | req | rec |
| Cookie banner only when you set non-essential cookies or similar storage                          | EU ePrivacy needs consent for non-essential storage; strictly necessary needs none | req | req | req | req | req |
| Prefer cookieless analytics so no banner is needed                                                | Fewer prompts, less legal risk                                                     | rec | rec | rec | rec | rec |
| If consent is needed: reject as easy as accept, no pre-ticked boxes, nothing fires before consent | CNIL and ICO enforcement focus                                                     | req | req | req | req | req |
| Terms of sale, refund and cancellation policy, delivery terms                                     | Consumer law; EU 14-day withdrawal right for distance sales with stated exceptions | n/a | req | n/a | n/a | n/a |
| Business identity: legal name, address, contact (imprint where required)                          | Required in the EU and UK for commercial sites                                     | rec | req | opt | opt | opt |
| Prices shown with currency and tax treatment                                                      | Consumer law and trust                                                             | n/a | req | n/a | n/a | n/a |
| Affiliate and sponsorship disclosure near the link                                                | FTC Endorsement Guides                                                             | opt | rec | rec | opt | opt |
| Email signup states what they get and links privacy; double opt-in                                | Consent records under GDPR; fewer spam complaints                                  | req | req | req | req | opt |
| Copyright or content license line in the footer                                                   | States reuse rights                                                                | rec | rec | rec | rec | rec |

## 12. Analytics

| Item                                                                             | Why                                         | Lnd | Sel | Blg | Prt | Doc |
|----------------------------------------------------------------------------------|---------------------------------------------|-----|-----|-----|-----|-----|
| Privacy-friendly analytics (self-hosted umami by default)                        | Traffic numbers without cookies or a banner | rec | req | rec | rec | rec |
| Script loaded with `defer`, from your own domain or analytics host listed in CSP | Does not block render; CSP allows it        | req | req | req | req | req |
| `data-domains` set so local and preview hits are not counted                     | Clean numbers                               | rec | rec | rec | rec | rec |
| Goal events on call to action and checkout clicks (`data-umami-event`)           | Measures what the site is for               | rec | req | opt | opt | opt |
| Search Console and Bing Webmaster for search queries                             | Analytics does not show search terms        | rec | req | rec | rec | rec |

## 13. Blog extras

| Item                                                              | Why                                         | Lnd | Sel | Blg | Prt | Doc |
|-------------------------------------------------------------------|---------------------------------------------|-----|-----|-----|-----|-----|
| RSS 2.0 or Atom feed with full content or a real summary          | Feed readers, newsletters, and aggregators  | n/a | n/a | req | rec | opt |
| `<link rel="alternate" type="application/rss+xml">` on every page | Feed autodiscovery                          | n/a | n/a | req | rec | opt |
| Visible published date and updated date on each post              | Readers and Google use them                 | n/a | n/a | req | rec | opt |
| Author page with Person JSON-LD                                   | E-E-A-T signals; byline target              | n/a | n/a | rec | n/a | n/a |
| Post list, archive, and tag pages                                 | Crawl paths to every post                   | n/a | n/a | req | opt | n/a |
| Per-post OG image                                                 | Posts share well                            | n/a | n/a | rec | opt | n/a |
| Reading-friendly typography: 60 to 75 characters per line         | Readability                                 | n/a | n/a | req | rec | req |
| Print stylesheet (`@media print`): hide nav, show link URLs       | People print and save posts as PDF          | n/a | n/a | rec | opt | rec |
| Code blocks with copy button (progressive)                        | Dev blogs and docs                          | n/a | n/a | opt | n/a | rec |
| Webmentions endpoint (`<link rel="webmention">`)                  | Cross-site replies without a comment system | n/a | n/a | opt | opt | n/a |

## 14. Selling extras

| Item                                                                        | Why                                                                     | Lnd | Sel | Blg | Prt | Doc |
|-----------------------------------------------------------------------------|-------------------------------------------------------------------------|-----|-----|-----|-----|-----|
| Hosted checkout via payment link (Stripe Payment Links, Lemon Squeezy)      | No server, no card data on your site, PCI scope stays with the provider | n/a | req | n/a | n/a | n/a |
| Merchant of record (Lemon Squeezy, Paddle) for digital goods sold worldwide | They collect and remit VAT and sales tax for you                        | n/a | rec | n/a | n/a | n/a |
| Pricing page with plans, what is included, FAQ                              | Answers objections before checkout                                      | n/a | req | n/a | n/a | n/a |
| Success and cancel pages, both `noindex`                                    | The provider redirects here after checkout                              | n/a | req | n/a | n/a | n/a |
| Checkout link works without JS (overlay is an enhancement)                  | No lost sale on script failure                                          | n/a | req | n/a | n/a | n/a |
| Product JSON-LD with real price and availability                            | Product snippets; must match the page                                   | n/a | req | n/a | n/a | n/a |
| Refund policy linked near the buy button                                    | Trust and consumer law                                                  | n/a | req | n/a | n/a | n/a |
| Support contact and response time                                           | Trust; fewer chargebacks                                                | n/a | req | n/a | n/a | n/a |
| Testimonials only real, with permission                                     | FTC rules on fake reviews                                               | opt | rec | n/a | opt | n/a |

## 15. Promoting extras

| Item                                                                       | Why                                                  | Lnd | Sel | Blg | Prt | Doc |
|----------------------------------------------------------------------------|------------------------------------------------------|-----|-----|-----|-----|-----|
| One primary call to action above the fold, repeated at the end             | Focus converts                                       | req | req | rec | rec | opt |
| Email capture form (listmonk public form by default) that works without JS | Owns the audience; static form POST needs no backend | req | rec | rec | opt | opt |
| Honeypot field or provider captcha on forms                                | Bot signups                                          | req | req | req | req | opt |
| Thank-you page, `noindex`                                                  | Confirms the signup; clean goal event                | req | rec | rec | opt | opt |
| Press kit page: logo files, screenshots, one-paragraph boilerplate         | Journalists and partners                             | rec | opt | n/a | opt | n/a |
| Social proof (logos, quotes, numbers) that is true                         | Trust                                                | rec | rec | n/a | rec | n/a |
| UTM-tagged links in campaigns                                              | Attributes traffic in analytics                      | rec | rec | opt | opt | n/a |

## 16. Ops

| Item                                                                                               | Why                                          | Lnd | Sel | Blg | Prt | Doc |
|----------------------------------------------------------------------------------------------------|----------------------------------------------|-----|-----|-----|-----|-----|
| Repo layout: `website/` holds the public files, plus `Makefile` and `nginx.conf`                   | Anyone can find the public root              | req | req | req | req | req |
| `make check`: HTML validity, links, head tags, JSON-LD parse, dash scan                            | Catches regressions before deploy            | req | req | req | req | req |
| `make serve` with `python3 -m http.server`                                                         | Local preview with no install                | rec | rec | rec | rec | rec |
| Docker image `nginx:alpine` copying `website/`                                                     | Same server in dev, CI, and prod             | rec | rec | rec | rec | rec |
| Traefik labels for host routing, TLS, redirect to HTTPS                                            | Certificates and routing handled at the edge | rec | rec | rec | rec | rec |
| Build path from the app-repo rule: Nixpacks, or Woodpecker for multi-part and Java                 | Matches the lone-site or multi-part builder  | rec | rec | rec | rec | rec |
| Uptime check on `/` and on `/robots.txt`                                                           | Learn about outages before visitors do       | rec | req | rec | opt | rec |
| `security.txt` `Expires` renewed yearly (calendar it)                                              | An expired file is treated as stale          | req | req | rec | rec | rec |
| Post-launch: verify Search Console and Bing, submit sitemap, test cards in each network's debugger | First index and first shares go right        | req | req | req | req | req |
| `docs/northstar.md` and a README for the site repo                                                 | House rule for every repo                    | req | req | req | req | req |
