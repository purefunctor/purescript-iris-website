---
name: verifying-iris-website
description: "Load this skill before changing styles, headers, CSP, routing, media, Vite configuration or build speed claims, and before reporting any website change complete."
---

# Verifying the Iris website

Pick checks by the files that a change touches. Add an automated check only for behaviour that can
break without a visible symptom, such as hydration, the development cache, and the CSP. A test that
repeats copy, styles, or constants fails on every intended edit and catches nothing else.

## Static delivery

Set security and cache headers in `public/_headers` and the CSP in `security.csp` in `astro.config.mjs`. Keep Monaco's style exception in `src/pages/playground.astro`.

The dev server answers Range requests and does not enforce the production CSP. In the production preview, seek to a later point in changed media, inspect changed response headers and check documentation swaps from another page for CSP errors when routing or policy changes.

Before publishing the site, check `dist/` against [Cloudflare's static asset limits](https://developers.cloudflare.com/workers/platform/limits/#static-assets). In the production preview, check that `/` loads, an unknown route returns 404 and response headers match `public/_headers`. Check `frame-ancestors` in the response headers separately from the HTML meta policy.

For build speed claims, use the benchmark inputs below. `purs` cannot compile the website itself because it uses Iris StyleX.

## Choose the checks

- If the change affects how a page looks, open the running Website portal and capture mobile and
  desktop viewports. Keep design choices out of browser test scripts, because the design changes
  often.
- If a check opens `/playground/` or `/playground/embed/`, wait for it with
  `agent-browser wait 'button[aria-label=Run]:enabled'`. The Run button turns on once the packages,
  language server and editor are ready, usually within three seconds. `wait --load networkidle` runs
  to its 25-second timeout there and still reports success.
- If the change touches generated assets, `public/_headers`, the CSP, the documentation router, or
  video seeking, check it in the production preview.
- If the change touches the Vite configuration or a development plugin, run the development cache
  check.
- If the change touches a build speed claim, run the build benchmark.

## Check production-only behaviour

The dev server runs Astro on Node.js. Production serves static files through Wrangler, which applies
`public/_headers`. `astro preview` ignores that file. To check production-only behaviour, build the
site and serve it with Wrangler:

```sh
pnpm build
amp orb service start website-production --command 'pnpm preview' --port 8787 --portal --title 'Website (Production)'
```

When you finish, run `amp orb service stop website-production`. Keep the preview out of `.amp/services.yaml`.

## Check the development cache

`scripts/test-dev-cache.mjs` runs a production build beside the running dev server. It then checks
that the build left the dev server's prebundles in place and that the landing page hydrates without
reoptimisation. The script needs agent-browser and a running dev server:

```sh
node scripts/test-dev-cache.mjs http://localhost:4321
```

## Run the build benchmark

`scripts/benchmark-builds.ts` measures the build times on the landing page. Its header describes the
method. The first run needs Bun, Spago, and network access. Pass the `purs` binary from an official
release and the Iris release that the landing page names:

```sh
bun scripts/benchmark-builds.ts --purs node_modules/purescript/purs.bin --iris "$(command -v iris)"
```

A full run takes about 25 minutes, and `purs` uses about 5 GB of memory. Stop the website service first
and run nothing else until it finishes, because other work skews the figures. Use the full run only to
update the published figures. To check the script or compare two versions, pass `--runs 1 --edits 5`.

Copy the figures, versions, and bar widths from the output into
`src/Website/Landing/Benchmarks.purs`. Report compiler time separately from Spago and Vite overhead.
