import { EDITOR_OPTIONS, EMBEDDED_EDITOR_OPTIONS } from "./editor-options.js";
import { highlight } from "./grammar.js";
import { openProject } from "./project.js";

const BREAK_BEFORE = "([{+";
const BREAK_AFTER = " \t})]?|/&.,;";
const SCROLLBAR_AND_CURSOR_WIDTH = 16;
const FIRST_ROWS = 500;

export async function showPreview({ host, embedded, onChange }) {
  const { project, state } = await openProject(embedded);
  onChange({ ...state, phase: "preview" });
  const file = project.files.find(({ path }) => path === state.active);
  if (!file) return () => {};

  const options = { ...EDITOR_OPTIONS, ...(embedded ? EMBEDDED_EDITOR_OPTIONS : {}) };
  const font = `${options.fontSize}px ${getComputedStyle(host).getPropertyValue("--font-mono")}`;
  await document.fonts.load(font);
  const context = document.createElement("canvas").getContext("2d");
  context.font = font;
  const charWidth = context.measureText("0").width;
  const lines = file.path.endsWith(".purs")
    ? colorBrackets(highlight(file.text))
    : file.text.split(/\r\n|\r|\n/).map((text) => [{ kind: "identifier", text }]);

  const observer = new ResizeObserver(() => onChange({ preview: layout(lines, options, charWidth, host, embedded) }));
  observer.observe(host);
  return () => observer.disconnect();
}

function layout(lines, options, charWidth, host, embedded) {
  const { lineHeight, padding } = options;
  const numbersWidth = Math.round(Math.max(options.lineNumbersMinChars, String(lines.length).length) * charWidth);
  const contentLeft = numbersWidth + (options.lineDecorationsWidth ?? 10) + (options.folding === false ? 0 : 16);
  const columns = Math.max(1, Math.floor((host.clientWidth - contentLeft - SCROLLBAR_AND_CURSOR_WIDTH) / charWidth));
  const rows = lines.flatMap((tokens, line) => wrap(tokens, columns).map((row, index) => ({ ...row, number: index ? "" : String(line + 1) })));
  const main = embedded ? lines.findIndex((tokens) => /^main\b/.test(tokens.map(({ text }) => text).join(""))) : -1;
  let scrollTop = 0;
  if (main >= 0) {
    const top = (line) => padding.top + rows.findIndex(({ number }) => number === String(line)) * lineHeight;
    const lowest = padding.top + rows.length * lineHeight + padding.bottom - host.clientHeight;
    let line = main + 1;
    while (line > 1 && top(line) > lowest) line--;
    scrollTop = top(line);
  }
  return {
    rows: rows.slice(0, Math.max(FIRST_ROWS, Math.ceil((scrollTop + host.clientHeight) / lineHeight))),
    current: String(Math.max(main, 0) + 1),
    scrollTop,
    fontSize: options.fontSize,
    lineHeight,
    paddingTop: padding.top,
    paddingBottom: padding.bottom,
    numbersWidth,
    contentLeft,
  };
}

function colorBrackets(lines) {
  let depth = 0;
  return lines.map((tokens) =>
    tokens.map((token) => {
      if (token.kind !== "delimiter") return token;
      if ("([{".includes(token.text)) return { ...token, kind: `bracket${depth++ % 3}` };
      if (")]}".includes(token.text)) return { ...token, kind: `bracket${(depth = Math.max(0, depth - 1)) % 3}` };
      return token;
    }),
  );
}

function wrap(tokens, columns) {
  const text = tokens.map((token) => token.text).join("");
  const leading = text.length - text.trimStart().length;
  const indent = leading < columns ? leading : 0;
  const starts = [0];
  let limit = columns;
  let candidate = 0;
  for (let at = 1; at < text.length; at++) {
    const [previous, next] = [text[at - 1], text[at]];
    if (next !== " " && ((BREAK_AFTER.includes(previous) && !BREAK_AFTER.includes(next)) || (!BREAK_BEFORE.includes(previous) && BREAK_BEFORE.includes(next)))) candidate = at;
    if (at < limit) continue;
    const end = candidate > starts.at(-1) && at - candidate < columns - indent ? candidate : at;
    starts.push(end);
    limit = end + columns - indent;
  }
  return starts.map((start, row) => {
    const end = starts[row + 1] ?? text.length;
    let offset = 0;
    const slices = [];
    for (const token of tokens) {
      const slice = token.text.slice(Math.max(0, start - offset), Math.max(0, end - offset));
      if (slice) slices.push({ kind: token.kind, text: slice });
      offset += token.text.length;
    }
    return { indent: row ? indent : 0, tokens: slices };
  });
}
