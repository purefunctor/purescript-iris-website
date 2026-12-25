
import { parse } from "es-module-lexer/js";
import { TraceMap, decodedMappings, encodedMappings, traceSegment } from "@jridgewell/trace-mapping";

const IMPORT_MAP_PREFIX = "iris-output/";
const SANDBOX = "/playground/sandbox.html";
const STYLEX = "@stylexjs/stylex";
const PROVIDED_NPM_SPECIFIER = /^(react(-dom)?(\/|$)|@stylexjs\/stylex$)/;
const NPM_DIRECTORY = "npm/";
const STATIC_IMPORT = -1;
const LOADS_WITHIN = 10_000;
const STARTS_WITHIN = 500;
const STARTS_WHILE_LOADING_WITHIN = 1_000;
const UNLOADABLE = "Could not load the program sandbox. Check your connection and run again.";

const onceRetryingFailures = (load) => {
  let promise = null;
  return () =>
    (promise ??= load().catch((error) => {
      promise = null;
      throw error;
    }));
};

const loadModules = onceRetryingFailures(async () => {
  const response = await fetch("/playground/modules.json");
  if (!response.ok) throw new Error(`Could not load npm modules: ${response.status}`);
  return response.json();
});
const STYLEX_COMPILER = "/playground/stylex.js";
const loadStylex = onceRetryingFailures(() => import(/* @vite-ignore */ STYLEX_COMPILER));
const loadTheme = onceRetryingFailures(async () => {
  const response = await fetch("/playground/frame.json");
  if (!response.ok) throw new Error(`Could not load the frame's theme: ${response.status}`);
  const { css, fonts } = await response.json();
  return {
    css,
    fonts: fonts.map(({ family, data }) => ({ family, data: Uint8Array.from(atob(data), (char) => char.charCodeAt(0)) })),
  };
});

export async function link(files) {
  const first = rewrite(files, {});
  if (!first.missing.some((specifier) => PROVIDED_NPM_SPECIFIER.test(specifier))) return { ...first, css: "" };
  const [bundle, compiler] = await Promise.all([
    loadModules(),
    first.missing.includes(STYLEX) ? loadStylex() : null,
  ]);
  const compiled = compiler ? compileStylexBeforeRewrite(files, compiler) : { files, css: "" };
  const vendor = Object.entries(bundle.files).map(([name, text]) => ({ path: `${NPM_DIRECTORY}${name}`, text }));
  const provided = Object.fromEntries(
    Object.entries(bundle.entries).map(([specifier, name]) => [specifier, `${NPM_DIRECTORY}${name}`]),
  );
  return { ...rewrite([...compiled.files, ...vendor], provided), css: compiled.css };
}

function compileStylexBeforeRewrite(files, compiler) {
  const rules = [];
  const compiled = files.map((file) => {
    if (!file.path.endsWith(".js") || !file.text.includes(STYLEX)) return file;
    const result = compiler.compile(file.text, `/${file.path}`, file.map);
    rules.push(...result.rules);
    return { path: file.path, text: result.code, map: result.map };
  });
  return { files: compiled, css: compiler.styleSheet(rules) };
}

const parsedImports = new Map();

function importsOf({ path, text }) {
  let parsed = parsedImports.get(path);
  if (parsed?.text !== text) parsedImports.set(path, (parsed = { text, imports: parse(text)[0] }));
  return parsed.imports;
}

function rewrite(files, provided) {
  const paths = new Set(files.map((file) => file.path));
  const linked = {};
  const maps = {};
  const staticImports = {};
  const missing = new Set();
  for (const file of files) {
    if (!file.path.endsWith(".js")) continue;
    const imports = importsOf(file);
    const edits = [];
    let text = "";
    let last = 0;
    const imported = (staticImports[`${IMPORT_MAP_PREFIX}${file.path}`] = []);
    for (const { n: specifier, s: start, e: end, d: dynamic } of imports) {
      if (specifier === undefined) continue;
      const relative = specifier.startsWith("./") || specifier.startsWith("../");
      if (!relative && !Object.hasOwn(provided, specifier)) {
        missing.add(specifier);
        continue;
      }
      const resolved = relative
        ? new URL(specifier, `https://iris.invalid/${file.path}`).pathname.slice(1)
        : provided[specifier];
      if (!paths.has(resolved)) missing.add(`${resolved} (imported by ${file.path})`);
      const importMapKey = `${IMPORT_MAP_PREFIX}${resolved}`;
      const replacement = dynamic === STATIC_IMPORT ? importMapKey : JSON.stringify(importMapKey);
      if (dynamic === STATIC_IMPORT) imported.push(importMapKey);
      edits.push({ start, end, replacement });
      text += file.text.slice(last, start) + replacement;
      last = end;
    }
    const code = text + file.text.slice(last);
    linked[`${IMPORT_MAP_PREFIX}${file.path}`] = code;
    if (file.map) {
      let map;
      const get = () => (map ??= rewriteMap(file.map, file.text, code, edits));
      Object.defineProperty(maps, file.path, { enumerable: true, get });
    }
  }
  return { files: linked, maps, imports: staticImports, missing: [...missing].sort() };
}

export function packageImports(imports, entry, modules) {
  const directories = new Set(modules.map(({ path }) => path.split("/")[0]));
  const reached = new Set([`${IMPORT_MAP_PREFIX}${entry}`]);
  const packages = new Set();
  for (const path of reached) {
    for (const imported of imports[path] ?? []) {
      (directories.has(imported.split("/")[1]) ? reached : packages).add(imported);
    }
  }
  return [...packages];
}

const lineStarts = (text) => [
  0,
  ...Array.from(text.matchAll(/\r\n|[\n\r\u2028\u2029]/g), (match) => match.index + match[0].length),
];

function position(starts, offset) {
  let low = 0;
  let high = starts.length;
  while (low + 1 < high) {
    const middle = (low + high) >>> 1;
    if (starts[middle] <= offset) low = middle;
    else high = middle;
  }
  return [low, offset - starts[low]];
}

function rewriteMap(map, before, after, edits) {
  if (!edits.length) return map;
  const oldLines = lineStarts(before);
  const newLines = lineStarts(after);
  const trace = new TraceMap(map);
  const mappings = newLines.map(() => new Map());
  const put = (offset, segment) => {
    const [line, column] = position(newLines, offset);
    mappings[line].set(column, [column, ...(segment?.slice(1) ?? [])]);
  };
  const move = (offset, segment) => {
    let shift = 0;
    for (const edit of edits) {
      if (offset < edit.start) break;
      if (offset < edit.end) return;
      shift += edit.replacement.length - (edit.end - edit.start);
    }
    put(offset + shift, segment);
  };
  const decoded = decodedMappings(trace);
  for (let line = 0; line < oldLines.length; line++) {
    const segments = decoded[line] ?? [];
    for (const segment of segments) move(oldLines[line] + segment[0], segment);
  }
  let shift = 0;
  for (const { start, end, replacement } of edits) {
    const [startLine, startColumn] = position(oldLines, start);
    const [endLine, endColumn] = position(oldLines, end);
    put(start + shift, traceSegment(trace, startLine, startColumn));
    shift += replacement.length - (end - start);
    put(end + shift, traceSegment(trace, endLine, endColumn));
  }
  return {
    ...map,
    mappings: encodedMappings(new TraceMap({
      ...map,
      mappings: mappings.map((line) => [...line.values()].sort((a, b) => a[0] - b[0])),
    })),
  };
}

export class Runner {
  #container;
  #onEvent;
  #current = null;
  #standby = null;
  #whenAnswered = null;

  constructor(container, onEvent) {
    this.#container = container;
    this.#onEvent = onEvent;
  }

  prepare(files, entry, css, preload) {
    if (this.#standby?.files === files && this.#standby.entry === entry) return;
    this.discardStandby();
    const create = () => {
      this.#standby = this.#load({ files, entry, css, preload, standby: true, shared: this.#current !== null });
    };
    if (!this.#current) return create();
    if (!this.#current.loaded) return;
    this.#whenAnswered = create;
    this.#current.frame.contentWindow.postMessage({ type: "ping" }, "*");
  }

  run(files, entry, css) {
    const standby = this.#standby?.files === files && this.#standby.entry === entry ? this.#standby : null;
    if (standby) this.#standby = null;
    this.discardStandby();
    this.stop();
    this.#start(standby ?? this.#load({ files, entry, css, preload: [], standby: false }));
  }

  stop() {
    if (this.#current) this.#remove(this.#current);
    this.#current = null;
    this.#whenAnswered = null;
  }

  discardStandby() {
    this.#whenAnswered = null;
    if (this.#standby) this.#remove(this.#standby);
    this.#standby = null;
  }

  dispose() {
    this.stop();
    this.discardStandby();
  }

  #load(program) {
    const { files, entry, css, preload } = program;
    const frame = document.createElement("iframe");
    frame.setAttribute("sandbox", "allow-scripts allow-forms");
    frame.setAttribute("referrerpolicy", "no-referrer");
    frame.setAttribute("aria-hidden", "true");
    frame.tabIndex = -1;
    frame.title = "Program sandbox";
    frame.style.cssText = "display:block;position:absolute;inset:0;width:100%;height:100%;border:0;visibility:hidden";
    const record = { ...program, frame, answered: false, loaded: false, prepared: false };
    const themeOrUnstyled = loadTheme().catch(() => null);
    record.listener = ({ source, data }) => {
      if (source !== frame.contentWindow || typeof data !== "object" || data === null) return;
      if (data.type === "ready") {
        record.answered = true;
        clearTimeout(record.deadline);
        clearTimeout(record.watchdog);
        themeOrUnstyled.then((theme) => {
          if (!frame.isConnected) return;
          if (!theme && record === this.#standby) return this.discardStandby();
          frame.contentWindow.postMessage({ type: "load", files, entry: `${IMPORT_MAP_PREFIX}${entry}`, css, theme, preload }, "*");
          record.loaded = true;
          if (record === this.#current) this.#post(record);
        });
      } else if (data.type === "prepared") {
        record.prepared = true;
      } else if (record !== this.#current) {
        return;
      } else if (data.type === "running") {
        clearTimeout(record.watchdog);
      } else if (data.type === "pong") {
        this.#whenAnswered?.();
        this.#whenAnswered = null;
      } else if (data.type === "view") {
        frame.removeAttribute("aria-hidden");
        frame.tabIndex = 0;
        frame.title = "Program view";
        frame.style.visibility = "visible";
        this.#onEvent({ type: "view" });
      } else if (["console", "error", "done"].includes(data.type)) {
        this.#onEvent({ type: data.type, level: String(data.level ?? ""), text: String(data.text ?? "") });
      }
    };
    window.addEventListener("message", record.listener);
    record.deadline = setTimeout(() => this.#fail(record), LOADS_WITHIN);
    frame.src = SANDBOX;
    this.#container.append(frame);
    return record;
  }

  #start(record) {
    this.#current = record;
    record.frame.style.position = "static";
    if (record.loaded) this.#post(record);
    else if (!record.answered) this.#watch(record);
  }

  #post(record) {
    record.frame.contentWindow.postMessage({ type: "run" }, "*");
    this.#watch(record);
  }

  #watch(record) {
    if (!record.shared) return;
    const patience = record.prepared ? STARTS_WITHIN : STARTS_WHILE_LOADING_WITHIN;
    record.watchdog = setTimeout(() => this.#replace(record), patience);
  }

  #replace({ files, entry, css }) {
    this.stop();
    this.discardStandby();
    this.#start(this.#load({ files, entry, css, preload: [], standby: false }));
  }

  #fail(record) {
    if (record === this.#standby) return this.discardStandby();
    if (record !== this.#current) return;
    if (record.standby) return this.#replace(record);
    this.stop();
    this.#onEvent({ type: "error", text: UNLOADABLE, unloadable: true });
  }

  #remove(record) {
    clearTimeout(record.deadline);
    clearTimeout(record.watchdog);
    window.removeEventListener("message", record.listener);
    record.frame.remove();
  }
}
