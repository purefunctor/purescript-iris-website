import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import React from "react";
import satori from "satori";
import sharp from "sharp";

const width = 1200;

export async function renderOpenGraphImage(height = 630): Promise<Uint8Array> {
  const banner = height === 320;
  const [inter, mark] = await Promise.all([
    readFile(resolve("node_modules/@fontsource/inter/files/inter-latin-600-normal.woff")),
    sharp("public/purescript-scan.svg").resize(height).png().toBuffer(),
  ]);

  const svg = await satori(
    React.createElement("div", {
      style: {
        display: "flex",
        alignItems: "center",
        justifyContent: "space-between",
        paddingLeft: 64,
        paddingRight: banner ? 48 : 16,
        width,
        height,
        backgroundImage: "linear-gradient(165deg, #ffe5f5, #f399d2)",
        color: "#381632",
        fontFamily: "Inter",
        fontSize: 102,
        fontWeight: 600,
        letterSpacing: -5,
        lineHeight: 0.95,
      },
    },
      React.createElement("div", { style: { whiteSpace: "pre" } }, banner ? "PureScript :: Iris" : "PureScript\n:: Iris"),
      React.createElement("img", {
        src: `data:image/png;base64,${mark.toString("base64")}`,
        width: height,
        height,
      }),
    ),
    { width, height, fonts: [{ name: "Inter", data: inter, weight: 600, style: "normal" }] },
  );

  return sharp(Buffer.from(svg)).png().toBuffer();
}
