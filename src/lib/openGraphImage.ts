import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import React from "react";
import satori from "satori";
import sharp from "sharp";

const width = 1200;

export async function renderOpenGraphImage(height = 630, documentationTitle?: string): Promise<Uint8Array> {
  const socialCard = height === 630;
  const artSize = socialCard ? 600 : height;
  const [inter, mark] = await Promise.all([
    readFile(resolve("node_modules/@fontsource/inter/files/inter-latin-600-normal.woff")),
    sharp("public/purescript-scan.svg").resize(artSize).png().toBuffer(),
  ]);

  const svg = await satori(
    React.createElement(
      "div",
      {
        style: {
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          paddingLeft: socialCard ? 48 : 0,
          gap: 48,
          width,
          height,
          backgroundImage: "linear-gradient(165deg, #ffe5f5, #f399d2)",
          color: "#381632",
          fontFamily: "Inter",
          fontSize: documentationTitle ? 84 : 96,
          fontWeight: 600,
          letterSpacing: "-0.055em",
          lineHeight: 0.96,
          whiteSpace: documentationTitle ? "normal" : "pre",
        },
      },
      socialCard
        ? React.createElement(
            "div",
            { style: { display: "flex", flexDirection: "column", gap: 44, width: 480 } },
            React.createElement("div", null, documentationTitle ?? "The fastest\nPureScript\ncompiler"),
            React.createElement(
              "div",
              { style: { fontSize: documentationTitle ? 32 : 40, letterSpacing: "-0.035em" } },
              documentationTitle ? "PureScript IRIS Documentation" : "PureScript IRIS",
            ),
          )
        : React.createElement("div", { style: { fontSize: 200 } }, "IRIS"),
      React.createElement("img", {
        src: `data:image/png;base64,${mark.toString("base64")}`,
        width: artSize,
        height: artSize,
      }),
    ),
    { width, height, fonts: [{ name: "Inter", data: inter, weight: 600, style: "normal" }] },
  );

  return sharp(Buffer.from(svg)).png().toBuffer();
}
