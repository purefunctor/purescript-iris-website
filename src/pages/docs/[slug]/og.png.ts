import type { APIRoute } from "astro";
import { pageHref, pageTitle, pages } from "#output/Website.Components.Documentation/index.js";
import { renderOpenGraphImage } from "#src/lib/openGraphImage";

export const prerender = true;

export function getStaticPaths() {
  return pages.map((page) => ({
    params: { slug: pageHref(page).split("/")[2] },
    props: { title: pageTitle(page) },
  }));
}

export const GET: APIRoute = async ({ props }) =>
  new Response(await renderOpenGraphImage(630, props.title), {
    headers: { "Content-Type": "image/png" },
  });
