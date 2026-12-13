import hovers from "#src/Website/Documentation/stylex-hovers.json";

export { default as reference } from "#src/Website/Documentation/StyleX/Iris.StyleX.purs.txt?raw";

export const hintLines = code => hovers[code] ?? {};
