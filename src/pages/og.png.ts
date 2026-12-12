import type { APIRoute } from "astro";
import { renderOpenGraphImage } from "#src/lib/openGraphImage";

export const prerender = true;

export const GET: APIRoute = async () =>
  new Response(await renderOpenGraphImage(), { headers: { "Content-Type": "image/png" } });
