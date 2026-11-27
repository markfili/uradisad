# Flutter Web alternatives for HR AKTIVIZAM

Research date: 2026-11-26. Produced by the `deep-research` workflow. It searched 5 angles and fetched 17 sources. It pulled 79 claims, of which 25 were checked by three skeptical reviewers each; 24 held up and 1 was disproved.

## Question

What are the best alternatives to Flutter Web (as of late 2026) for putting this app on the web? The app is small and read-only: a single-screen directory of Croatian civic organizations, with data loaded as JSON from GitHub raw, built with Riverpod. Options compared:

1. Flutter Web itself
2. Jaspr, a web framework written in Dart
3. A separate lightweight website (Astro/Eleventy, React/Svelte/Vue) that reuses the JSON
4. Tools that target mobile and web together (React Native Web, Compose Multiplatform, Capacitor/Ionic)

Criteria: SEO and how well search engines can index it, first load and download size, accessibility, code and data reuse, upkeep for one developer, and hosting (GitHub Pages).

## Summary

For a small, read-only directory that should be findable in search, Flutter Web is the weakest fit:

- It draws everything on a canvas, which search engines can't read as text.
- Its rendering engine alone is about 1.1–1.5 MB before any app code.
- Flutter's own docs say it is meant for web apps, not websites.

The best alternative is **Jaspr**:

- It's written in Dart and its components look like Flutter's.
- In static mode, `jaspr build` outputs plain HTML that search engines can read, and it deploys to GitHub Pages.
- The Flutter team moved dart.dev, flutter.dev and docs.flutter.dev to it.
- It can reuse the app's Dart models and data-loading code, but not its Flutter widgets or Riverpod-based UI.

A static site generator (Astro or Eleventy) would give the same SEO and hosting benefits but reuse none of the Dart code. Options 3 and 4 had no claims that held up, so they still need separate research.

## Findings

### 1. Flutter Web draws on a canvas; the renderer that produced normal page markup is gone
**Confidence: high.** Votes: 3-0 for the renderers and the removal announcement, 2-1 for the 3.29 version.

Flutter Web renders through CanvasKit or Skwasm, using WebGL or WebGPU, not normal page markup (the DOM). The HTML renderer was announced for removal in August 2024 and was removed in Flutter 3.29. Only those two renderers remain.

- The August 2024 announcement says `--web-renderer=html` and `auto` stop working.
- The 3.29 version comes from a secondary blog plus the official breaking-change docs.
- One reviewer disputed the version number: the announcements only said "the first stable release of 2025", and one community post links the removal to 3.32.

Sources:
- https://docs.flutter.dev/platform-integration/web/renderers
- https://groups.google.com/g/flutter-announce/c/JqkMe7cPkQo
- https://sagnikbhattacharya.com/blog/flutter-web-skwasm-vs-canvaskit

### 2. The rendering engine sets a minimum download size; canvas rendering hurts load time and SEO
**Confidence: medium.** Votes: 2-1 for the sizes, 3-0 for the load-time and SEO cost.

Before any app code, the rendering engine alone is about 1.5 MB with CanvasKit or about 1.1 MB with Skwasm.

- A Google post says drawing on a canvas costs load time and SEO compared with normal HTML pages.
- The Flutter team says canvas rendering suits static, text-heavy content poorly.

Caveats:
- The sizes come from the Flutter team's announcement and are repeated in the docs.
- Calling them a "minimum" is our inference.
- The Google post is partly promotional.
- Skwasm and WebAssembly reduce the load-time cost.
- A third-party benchmark with exact sizes was disproved (see "Disproved claims" below), so there is no confirmed size for a real app.

Sources:
- https://groups.google.com/g/flutter-announce/c/JqkMe7cPkQo
- https://opensource.googleblog.com/2026/04/jaspr-why-web-development-in-dart-might-just-be-a-good-idea.html
- https://docs.flutter.dev/platform-integration/web/renderers

### 3. WebAssembly is ready for production but opt-in, and on by default only in Chrome-based browsers
**Confidence: high.** Votes: 3-0 for the browser defaults and the 5% figure, 2-1 for "ready for production".

You turn WebAssembly on with `--wasm`. The default build still compiles to JavaScript (dart2js) and uses CanvasKit.

- WebAssembly adds at most about 5% to the compressed download.
- By default it runs only in Chrome-based browsers, version 137 and up.
- Safari and Firefox get the JavaScript build with CanvasKit unless `wasmAllowList` opts them in.
- So many non-Chrome users still download the larger CanvasKit engine.

The official docs (updated 2026-11-11, Flutter 3.50) list these `wasmAllowList` defaults: `blink: true`, `webkit: false`, `gecko: false`. The 5% figure comes from the Flutter team and doesn't say how it was measured.

Sources:
- https://flutter.dev/blog/try-flutter-web-with-webassembly-week
- https://docs.flutter.dev/platform-integration/web/wasm
- https://startdebugging.net/2026/09/canvaskit-vs-skwasm-for-flutter-web-in-2026/

### 4. GitHub Pages runs Flutter's WebAssembly build single-threaded only
**Confidence: medium.** Votes: 3-0 for the docs, 2-1 for the blog.

Multithreaded Skwasm needs two response headers that GitHub Pages can't set:
- `Cross-Origin-Opener-Policy: same-origin`
- `Cross-Origin-Embedder-Policy: credentialless` or `require-corp`

Without them the app doesn't break. It falls back to running single-threaded, or to the JavaScript build with CanvasKit.

- The header names come from the docs.
- The GitHub Pages limitation is our inference from Pages not allowing custom headers, backed by an open GitHub community discussion.
- Workarounds such as a service worker were mentioned but not checked.
- A read-only directory gains little from multithreading anyway.

Sources:
- https://docs.flutter.dev/platform-integration/web/wasm
- https://flutter.dev/blog/try-flutter-web-with-webassembly-week

### 5. Flutter's docs point SEO-focused, text-heavy sites away from Flutter Web
**Confidence: high.** Votes: 3-0 for the docs and the Jaspr README, 2-1 for the announcement.

For this kind of content, the Flutter docs recommend Jaspr or plain HTML. They say Jaspr makes SEO work like it does on a traditional website. The Jaspr README quotes the same position: Flutter Web is for web apps, not websites.

- The removal announcement advises apps that need HTML output to look at other Dart web frameworks.
- That it means Jaspr specifically is our inference.
- Jaspr is a community package, not an official Flutter product.
- The docs also suggest another option: a Flutter app plus a separate HTML landing page.

Sources:
- https://docs.flutter.dev/platform-integration/web/renderers
- https://github.com/schultek/jaspr
- https://groups.google.com/g/flutter-announce/c/JqkMe7cPkQo

### 6. Jaspr's static mode outputs plain HTML that GitHub Pages can host
**Confidence: high.** Vote: 3-0.

Jaspr is a Dart web framework with three modes:
- a single-page app
- server-side rendering
- static site generation

In static mode, `jaspr build` turns each page into plain HTML, with optional client-side JavaScript to make it interactive. The output deploys to any static host, including GitHub Pages. Search engines can read it, and Jaspr can generate a sitemap.

Limitations:
- Static mode doesn't support routes with parameters, so every page must be listed in advance.
- A site served under a repo subpath needs a base path set.
- All data must be available at build time.
- Jaspr hasn't reached version 1.0 yet (currently around 0.23.x).

Sources:
- https://docs.jaspr.site/dev/static_sites
- https://pub.dev/packages/jaspr/changelog
- https://github.com/schultek/jaspr
- https://opensource.googleblog.com/2026/04/jaspr-why-web-development-in-dart-might-just-be-a-good-idea.html
- https://flutter.dev/blog/we-rebuilt-flutters-websites-with-dart-and-jaspr

### 7. The Flutter team runs its own large sites on Jaspr
**Confidence: high.** Vote: 3-0.

The Flutter team moved dart.dev, flutter.dev and docs.flutter.dev to Jaspr, replacing Eleventy and Wagtail. The sites have 3,900+ pages and 1M+ users a month, which shows Jaspr works in production for content sites.

Caveats:
- The Flutter blog post (2026-04-15) and the Google Open Source Blog both report it, but both are first-party and promotional.
- Neither gives SEO or speed measurements.
- The Jaspr creator's consultancy helped with the move.
- The post admits occasional problems with Dart's web tooling and with Jaspr.

Sources:
- https://flutter.dev/blog/we-rebuilt-flutters-websites-with-dart-and-jaspr
- https://opensource.googleblog.com/2026/04/jaspr-why-web-development-in-dart-might-just-be-a-good-idea.html

### 8. Code reuse with Jaspr: models and logic yes, widgets no
**Confidence: medium.** Vote: 3-0.

Jaspr's components look like Flutter's (for example `StatelessComponent`) but produce HTML and CSS.

- A Flutter app and a Jaspr site can share models, business logic and validation, up to 100% of it.
- Flutter widgets can't be shared.
- A Flutter app can be embedded inside a Jaspr page, but only in the browser. That part is drawn on a canvas, so search engines can't read it.

Caveats:
- The 100% figure is a best case from a guest post by a Jaspr user at Netlight.
- The README says Jaspr deliberately doesn't copy Flutter exactly.

What it means for this app:
- Reusable: the `ActivismSource` and category models and the JSON parsing.
- Needs a rewrite: the Riverpod-based UI, as Jaspr components.
- Not checked: whether the Riverpod state and the Retrofit/Freezed models can be shared without Flutter-only imports.

Sources:
- https://opensource.googleblog.com/2026/04/jaspr-why-web-development-in-dart-might-just-be-a-good-idea.html
- https://github.com/schultek/jaspr
- https://pub.dev/packages/jaspr/changelog

## Disproved claims

- **A benchmark of exact download sizes** (vote 0-3). It claimed that a test app on Flutter 3.47.4 downloads about 1.65 MB with Skwasm (brotli-compressed), about 1.98 MB with CanvasKit's Chrome-only variant and 2.7 MB with full CanvasKit. All three reviewers rejected it. Source: https://startdebugging.net/2026/09/canvaskit-vs-skwasm-for-flutter-web-in-2026/

## Caveats and gaps

- **Options 3 and 4 are unresearched.** No claims held up for separate websites (Astro, Eleventy, React, Svelte, Vue). None held up for tools that target mobile and web together (React Native Web, Compose Multiplatform, Capacitor/Ionic).
- **No data on accessibility or real-world load times** for a small Flutter web app.
- **Most of the Jaspr evidence comes from its authors and Google.** It's promotional and has no independent SEO or speed measurements.
- **Jaspr is a maintenance risk:** it hasn't reached version 1.0 and has a small ecosystem.
- **The Flutter Web details are time-sensitive:** the 3.29 removal and the 3.50 WebAssembly defaults.

## Open questions

1. How do Astro or Eleventy compare with Jaspr on upkeep for one developer, given they would reuse only the JSON and none of the Dart code?
2. Can Jaspr reuse the app's existing models, repository and Riverpod providers without Flutter-only imports (`dart:ui`, `shared_preferences`)? Jaspr has its own Riverpod-compatible packages, which weren't checked.
3. How do React Native Web, Compose Multiplatform for web and Capacitor/Ionic compare on SEO, download size and accessibility?
4. How does a small Flutter web app (CanvasKit vs WebAssembly) compare with a Jaspr static build of the same directory on first-load size and Lighthouse/SEO scores?

## Sources

| Source | Quality | Topic |
|---|---|---|
| https://docs.flutter.dev/platform-integration/web/renderers | primary | Flutter Web |
| https://docs.flutter.dev/platform-integration/web/wasm | primary | Flutter Web |
| https://groups.google.com/g/flutter-announce/c/JqkMe7cPkQo | primary | Flutter Web |
| https://flutter.dev/blog/try-flutter-web-with-webassembly-week | primary | Flutter Web |
| https://startdebugging.net/2026/09/canvaskit-vs-skwasm-for-flutter-web-in-2026/ | blog | Flutter Web |
| https://sagnikbhattacharya.com/blog/flutter-web-skwasm-vs-canvaskit | blog | Flutter Web |
| https://flutter.dev/blog/we-rebuilt-flutters-websites-with-dart-and-jaspr | primary | Jaspr |
| https://opensource.googleblog.com/2026/04/jaspr-why-web-development-in-dart-might-just-be-a-good-idea.html | primary | Jaspr |
| https://docs.jaspr.site/dev/static_sites | primary | Jaspr |
| https://pub.dev/packages/jaspr/changelog | primary | Jaspr |
| https://github.com/schultek/jaspr | primary | Jaspr |
| https://appwrite.io/blog/post/announcing-jaspr-support | blog | Jaspr |
| https://cloudcannon.com/blog/eleventy-11ty-vs-astro/ | blog | Static site generators |
| https://gautamkhorana.com/static-site-generators/compare/astro-vs-eleventy/ | blog | Static site generators |
| https://dev.to/kanta13jp1/flutter-web-in-production-seo-core-web-vitals-and-pwa-at-scale-4m4d | blog | Experience moving off Flutter Web |
| https://satyendra-in.pages.dev/blog/Enhancing-SEO-in-Flutter-Web-Projects-with-Nextjs-Integration | blog | Experience moving off Flutter Web |
| https://medium.com/@flutter-app/is-flutter-web-finally-ready-for-production-a2d928211a2d | unreliable | Experience moving off Flutter Web |
