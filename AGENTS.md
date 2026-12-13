# iris-lang.com

Astro renders React islands from PureScript compiled with Iris. Cloudflare Workers Static Assets serves the site.

- Before changing the architecture, hosting model or build pipeline, explain the proposal and wait for the user's decision.
- Comments are banned.
- Prefer PureScript over JavaScript FFI and FFI over configuration. Share code to remove duplication across pages or components.
- Keep page loads, navigation and development fast. Load client modules and dependencies only on pages that need them.

## Compiler evidence

- Check site claims against `purefunctor/purescript-iris` before making or weakening them. Show real output.
- Check docs against the stable release. Test playground behaviour with its deployed compiler. Keep benchmarks tied to measured versions. For Registry compatibility, check `tests-compatibility` and its CI workflows. For build speed, run the benchmark in `verifying-iris-website`.
- Use Iris MCP alongside source for PureScript questions. After PureScript edits, call `iris.wait` before querying, read the build outcome and check `iris.diagnostics`. Without MCP, follow `iris skills get watch` using the same watcher.

## Static output and the CSP

- Export `prerender = true` from every page and endpoint. Nothing runs per request.
- Keep inline scripts and styles identical across documentation pages. The router retains the first page's CSP. Allow `unsafe-inline` for styles only on the playground for Monaco.

## Workflows

Load the matching skills before acting. Without a skill loader, read `.agents/skills/<name>/SKILL.md`.

- `editing-iris-frontend` for page, component, style, FFI or media changes except prose-only edits.
- `verifying-iris-website` before changing headers, CSP, routing or Vite, and before reporting any change complete.
- `updating-iris` for compiler upgrades and release docs.
- `preparing-iris-commits` before committing, preparing a branch for publication or merging.
