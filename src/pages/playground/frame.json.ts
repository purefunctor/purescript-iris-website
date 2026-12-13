import type { APIRoute } from "astro";
import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { layerOrder } from "#src/lib/inlineStyles";

export const prerender = true;

const FONTS = [
  { family: "InterVariable", file: "node_modules/inter-ui/variable-latin/InterVariable-subset.woff2" },
  {
    family: "JetBrains Mono Variable",
    file: "node_modules/@fontsource-variable/jetbrains-mono/files/jetbrains-mono-latin-wght-normal.woff2",
  },
];

export const GET: APIRoute = async () => {
  const css = `${layerOrder}
@layer reset {
  *, ::before, ::after { box-sizing: border-box; }
  html {
    background-color: #fffdfe;
    color: #381632;
    color-scheme: light;
    font-family: InterVariable, sans-serif;
    font-size: 14px;
    font-synthesis: none;
    line-height: 1.5;
    -webkit-font-smoothing: antialiased;
  }
  body { margin: 0; }
  button, input, select, textarea { color: inherit; font: inherit; }
  code, pre, kbd, samp { font-family: "JetBrains Mono Variable", monospace; }
  ::selection { background: #fce0f2; }
}
`;
  const fonts = await Promise.all(
    FONTS.map(async ({ family, file }) => ({ family, data: (await readFile(resolve(file))).toString("base64") })),
  );
  return new Response(JSON.stringify({ css, fonts }), { headers: { "Content-Type": "application/json" } });
};
