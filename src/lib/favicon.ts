import { readFile } from "node:fs/promises";

export async function renderFavicon({ rounded = true } = {}): Promise<string> {
  const logo = await readFile("public/purescript-scan.svg", "utf8");
  return `<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 1536 1536">
    <title>IRIS | The fastest PureScript compiler</title>
    <linearGradient id="pink" x1="40%" y1="0%" x2="60%" y2="100%">
      <stop stop-color="#ffe5f5"/><stop offset="1" stop-color="#f399d2"/>
    </linearGradient>
    <rect width="100%" height="100%" rx="${rounded ? "22%" : 0}" fill="url(#pink)"/>
    ${logo}
  </svg>`;
}
