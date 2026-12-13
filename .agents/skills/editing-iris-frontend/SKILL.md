---
name: editing-iris-frontend
description: "Load this skill when building, debugging or reviewing Astro pages, React islands, PureScript components, StyleX, FFI imports or media playback. Skip prose-only edits."
---

# Iris frontend

Start at the route in `src/pages`. Follow its `#output` import to the `Website.*` module in `src/Website`. For documentation or playground work, read `src/Website/Documentation/AGENTS.md` or `playground/AGENTS.md` respectively, even if the route lives elsewhere.

For rendering or hydration faults, compare PureScript with the emitted JavaScript (`iris.javascript` when available), then inspect Vite/Astro output and static headers. Fix the stage that introduced the fault.

## Components and imports

- Export the main `ReactComponent` as `component`. Import it qualified: `import Website.Landing.Index as Index`, then `Index.component`. Astro and JavaScript use that export. Give additional components descriptive names and name effectful `Component props` constructors after their content, such as `header`.
- Use `#src/*` and `#output/*` across directories. In FFI, use `#src/Website/...` even for neighbouring JavaScript. Iris copies FFI into `output/`, breaking relative paths.
- Import React Aria by component subpath, such as `react-aria-components/Button`. Add each new FFI npm package or React Aria subpath to `optimizeDeps.include` in `astro.config.mjs` to avoid a first-visit dev reload.
- Use `Website.Components.VideoPlayer`. Static assets ignore Range requests, so streamed media cannot seek and Safari cannot play it.

## Styles and design

- Write styles in PureScript with `Iris.StyleX` following `iris skills get stylex`. Move styles to a colocated module only when at least three components share them. Preserve the exact bounds in `Website.Breakpoints`.
- Render dynamic styles only on the client. Their inline CSS variables violate the CSP in server-rendered HTML.
- Follow `Website.SiteLayout` for the light editorial theme: Inter for text, JetBrains Mono for code and orchid accents. Reuse the rounded code windows and tactile controls. Keep prose plain and let spacing separate sections.
- Reuse `Website.Components.SiteNav`. At `upTo600`, keep accessible names when icons replace visible labels.
- For landing examples, pair the source with output from the same build as in `src/Website/Landing/Index.js`. When a helper explains the result, show its definition in a separate labelled code window. In an animation, show the edit that causes the diagnostic before revealing it.
