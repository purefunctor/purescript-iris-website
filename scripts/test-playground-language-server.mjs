
import assert from "node:assert/strict";
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { SourceMap } from "node:module";
import { dirname } from "node:path";
import { join } from "node:path";
import { archiveUrl, CONCURRENT_DOWNLOADS, mapConcurrently, resolveClosure, unpackPackage } from "../playground/packages/registry.js";

const root = new URL("..", import.meta.url).pathname;
const dist = join(root, "public/playground/language-server");
const archives = join(root, "playground/.cache/archives");
const stress = process.argv.includes("--stress");
const all = process.argv.includes("--all");

const ROOTS = ["prelude", "effect", "console", "arrays", "maybe", "either", "strings", "foldable-traversable", "aff"];
const PROJECT = "file:///project/";

const UTIL = `module Util (double, answer) where

import Prelude

double :: Int -> Int
double x = x * 2

foreign import answer :: Int
`;

const UTIL_JS = `export const answer = 42;
`;

const MAIN = `module Main where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..), fromMaybe)
import Data.String as String
import Data.Time.Duration (Milliseconds(..))
import Effect (Effect)
import Effect.Aff (delay, launchAff_)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Util (answer, double)

total :: Int
total = Array.foldl (+) 0 (Array.range 1 10)

firstEven :: Maybe Int
firstEven = Array.find (\\x -> x \`mod\` 2 == 0) [ 1, 3, 4, 5 ]

main :: Effect Unit
main = launchAff_ do
  delay (Milliseconds 1.0)
  liftEffect $ log $ String.toUpper "sum: " <> show (double total + answer)
  liftEffect $ log $ show (fromMaybe 0 firstEven)
`;

const timings = [];
const time = async (label, action) => {
  const started = performance.now();
  const result = await action();
  timings.push([label, performance.now() - started]);
  return result;
};

const { default: _init, initSync, LanguageServer } = await import(join(dist, "language_server.js"));
const module = readFileSync(join(dist, "language_server_bg.wasm"));
const exports = await time("Instantiate", () => initSync({ module }));
const server = new LanguageServer();

let nextId = 1;
const request = (method, params) => {
  const id = nextId++;
  const outgoing = JSON.parse(server.handle(JSON.stringify({ jsonrpc: "2.0", id, method, params })));
  const response = outgoing.find((message) => message.id === id);
  if (response.error) throw new Error(`${method}: ${response.error.message}`);
  return response.result;
};
const notify = (method, params) =>
  JSON.parse(server.handle(JSON.stringify({ jsonrpc: "2.0", method, params })));
const drainDiagnostics = () => {
  const published = new Map();
  for (let next = server.nextDiagnostics(); next; next = server.nextDiagnostics()) {
    const { params } = JSON.parse(next);
    published.set(params.uri, params.diagnostics);
  }
  return published;
};
const errors = (diagnostics) => (diagnostics ?? []).filter((diagnostic) => diagnostic.severity === 1);

const initialized = request("initialize", {
  capabilities: { textDocument: { hover: { contentFormat: ["markdown", "plaintext"] } } },
});
console.log(`Server: ${initialized.serverInfo.name} ${initialized.serverInfo.version}`);
notify("initialized", {});

const index = JSON.parse(readFileSync(join(root, "playground/packages/index.json"), "utf8"));
const closure = all
  ? Object.entries(index.packages).map(([name, entry]) => ({ name, ...entry }))
  : resolveClosure(index, ROOTS);
const fetchPackages = (entries) =>
  mapConcurrently(
    entries,
    CONCURRENT_DOWNLOADS,
    async (entry) => {
      const cached = join(archives, `${entry.name}-${entry.version}.tar.gz`);
      let archive;
      if (existsSync(cached)) {
        archive = readFileSync(cached);
      } else {
        const response = await fetch(archiveUrl(entry));
        if (!response.ok) throw new Error(`${archiveUrl(entry)}: ${response.status}`);
        archive = new Uint8Array(await response.arrayBuffer());
        mkdirSync(archives, { recursive: true });
        writeFileSync(cached, archive);
      }
      return { name: entry.name, files: await unpackPackage(entry, archive) };
    },
  );
const packages = await time(`Fetch and unpack ${closure.length} packages`, () => fetchPackages(closure));
const files = packages.flatMap((pkg) => pkg.files);
const sourceBytes = files.reduce((total, file) => total + file.text.length, 0);
console.log(
  `Packages: ${closure.length} from package set ${index.packageSet.version}, ` +
    `${files.length} files, ${(sourceBytes / 1024).toFixed(0)} KiB of source`,
);
const loaded = await time("iris/setPackages", () => request("iris/setPackages", { packages }));
assert.ok(loaded.sources > 200, `expected package sources, got ${loaded.sources}`);
const packagesMemory = exports.memory.buffer.byteLength;

const open = (path, text, languageId = "purescript") =>
  notify("textDocument/didOpen", { textDocument: { uri: PROJECT + path, languageId, version: 1, text } });
open("src/Util.js", UTIL_JS, "javascript");
open("src/Util.purs", UTIL);
open("src/Main.purs", MAIN);
const first = await time("First diagnostics (cold)", drainDiagnostics);
for (const path of ["src/Main.purs", "src/Util.purs"]) {
  assert.ok(first.has(PROJECT + path), `no diagnostics published for ${path}`);
  assert.deepEqual(errors(first.get(PROJECT + path)), [], `unexpected errors in ${path}`);
}

const main = PROJECT + "src/Main.purs";
const at = (text, needle, offset = 0) => {
  const index = text.indexOf(needle) + offset;
  const before = text.slice(0, index).split("\n");
  return { line: before.length - 1, character: before.at(-1).length };
};
const position = (needle, offset) => ({ textDocument: { uri: main }, position: at(MAIN, needle, offset) });

const generated = await time("iris/generated", () => request("iris/generated", { uri: main }));
assert.equal(generated.status, "generated");
assert.equal(generated.path, "Main/index.js");
assert.equal(generated.map.version, 3);
assert.deepEqual(generated.map.sources, [main]);
assert.ok(generated.map.mappings.length > 0);
assert.match(generated.text, /export/);
assert.equal(generated.files, undefined, "generated returns one module, not its dependency closure");

const coordinatesUri = PROJECT + "src/Coordinates.purs";
const COORDINATES = 'module Coordinates where\n\nvalues = [ "😀", "next" ]\n';
open("src/Coordinates.purs", COORDINATES);
const coordinates = request("iris/generated", { uri: coordinatesUri });
assert.equal(coordinates.status, "generated");
const generatedPoint = at(coordinates.text, '"next"');
const sourcePoint = at(COORDINATES, '"next"');
const mapped = new SourceMap(coordinates.map).findEntry(generatedPoint.line, generatedPoint.character);
assert.equal(mapped.originalSource, coordinatesUri);
assert.equal(mapped.originalLine, sourcePoint.line);
assert.equal(mapped.originalColumn, sourcePoint.character);
assert.equal(mapped.generatedLine, generatedPoint.line);
assert.equal(mapped.generatedColumn, generatedPoint.character);

notify("textDocument/didChange", {
  textDocument: { uri: coordinatesUri, version: 2 },
  contentChanges: [{ text: COORDINATES.replace("values =", "\nvalues =") }],
});
const shifted = request("iris/generated", { uri: coordinatesUri });
assert.equal(shifted.text, coordinates.text);
const shiftedPoint = new SourceMap(shifted.map).findEntry(generatedPoint.line, generatedPoint.character);
assert.equal(shiftedPoint.originalLine, sourcePoint.line + 1);
assert.equal(shiftedPoint.originalColumn, sourcePoint.character);
notify("textDocument/didChange", {
  textDocument: { uri: coordinatesUri, version: 3 },
  contentChanges: [{ text: "module Coordinates where\nvalues = [" }],
});
const syntaxFailure = request("iris/generated", { uri: coordinatesUri });
assert.equal(syntaxFailure.status, "failed");
assert.ok(syntaxFailure.errors.some(({ uri, diagnostic }) => uri === coordinatesUri && diagnostic.severity === 1));
assert.equal(syntaxFailure.map, undefined);
notify("textDocument/didClose", { textDocument: { uri: coordinatesUri } });

for (const params of [
  {}, { uri: 42 }, { uri: "not a URI" },
  { uri: coordinatesUri }, { uri: PROJECT + "src/Util.js" },
]) {
  const id = nextId++;
  const response = JSON.parse(server.handle(JSON.stringify({
    jsonrpc: "2.0", id, method: "iris/generated", params,
  }))).find((message) => message.id === id);
  assert.equal(response.error?.code, -32602, `invalid generated params: ${JSON.stringify(params)}`);
}

const hover = await time("Hover", () => request("textDocument/hover", position("log $ String", 1)));
assert.match(JSON.stringify(hover), /String -> Effect Unit/);

const completion = await time("Completion (cold)", () =>
  request("textDocument/completion", position("Array.range", 6)),
);
const labels = (completion.items ?? completion).map((item) => item.label);
assert.ok(labels.includes("range"), "completion after Array. should offer range");
await time("Completion (warm)", () => request("textDocument/completion", position("Array.range", 6)));

const definition = await time("Definition", () =>
  request("textDocument/definition", position("launchAff_ do", 1)),
);
assert.match(JSON.stringify(definition), /file:\/\/\/packages\/aff\/src\/Effect\/Aff\.purs/);

const references = await time("References", () =>
  request("textDocument/references", {
    textDocument: { uri: PROJECT + "src/Util.purs" },
    position: at(UTIL, "double x", 1),
    context: { includeDeclaration: true },
  }),
);
assert.ok(references.some((location) => location.uri === main), "references should reach Main");

await time("Semantic tokens", () => request("textDocument/semanticTokens/full", { textDocument: { uri: main } }));
await time("Document symbols", () => request("textDocument/documentSymbol", { textDocument: { uri: main } }));
const formatted = await time("Formatting", () =>
  request("textDocument/formatting", { textDocument: { uri: main }, options: { tabSize: 2, insertSpaces: true } }),
);
assert.ok(Array.isArray(formatted));

const change = (version, needle, replacement) => {
  const start = at(MAIN, needle);
  const end = at(MAIN, needle, needle.length);
  notify("textDocument/didChange", {
    textDocument: { uri: main, version },
    contentChanges: [{ range: { start, end }, text: replacement }],
  });
};
change(2, "Array.foldl (+) 0 (Array.range 1 10)", '"ten"');
const generatedFailure = request("iris/generated", { uri: main });
assert.equal(generatedFailure.status, "failed");
assert.ok(generatedFailure.errors.some(({ uri, diagnostic }) => uri === main && diagnostic.severity === 1));
assert.equal(generatedFailure.text, undefined);
assert.equal(generatedFailure.map, undefined);
assert.equal(
  request("iris/generated", { uri: PROJECT + "src/Util.purs" }).status, "generated",
  "an unrelated broken source must not prevent generating Util",
);
const broken = await time("Diagnostics after an edit", drainDiagnostics);
assert.ok(errors(broken.get(main)).length > 0, "a String total should not type check");
notify("textDocument/didChange", { textDocument: { uri: main, version: 3 }, contentChanges: [{ text: MAIN }] });
assert.deepEqual(errors(drainDiagnostics().get(main)), []);
assert.deepEqual(request("iris/generated", { uri: main }), generated, "fixing the source restores generation");

const UNIMPORTED = MAIN + "\nmatches = unsafeRege\n";
notify("textDocument/didChange", { textDocument: { uri: main, version: 4 }, contentChanges: [{ text: UNIMPORTED }] });
drainDiagnostics();
const unimported = request("textDocument/completion", {
  textDocument: { uri: main },
  position: at(UNIMPORTED, "unsafeRege\n", "unsafeRege".length),
});
assert.ok(
  (unimported.items ?? unimported).some(
    (item) => item.label === "unsafeRegex" && item.labelDetails?.description === "Data.String.Regex.Unsafe",
  ),
  "completion should offer unsafeRegex from Data.String.Regex.Unsafe, which nothing imports",
);
notify("textDocument/didChange", { textDocument: { uri: main, version: 5 }, contentChanges: [{ text: MAIN }] });
assert.deepEqual(errors(drainDiagnostics().get(main)), []);

const emitted = await time("iris/emit", () => request("iris/emit", {}));
assert.equal(emitted.status, "emitted");
assert.deepEqual(emitted.modules.map((module) => module.name), ["Main", "Util"]);
assert.deepEqual(emitted.files.find((file) => file.path === generated.path), {
  path: generated.path, text: generated.text, map: generated.map,
});
for (const file of emitted.files) {
  if (file.path.endsWith("/index.js")) {
    assert.equal(file.map?.version, 3, `${file.path} should have a v3 map`);
    assert.equal(file.map.sources.length, 1);
    assert.ok(server.readSource(file.map.sources[0]), `${file.path} should map to a known source URI`);
  } else {
    assert.ok(!Object.hasOwn(file, "map"), `${file.path}: FFI/runtime must not have a map`);
  }
}
assert.ok(emitted.files.some((file) => file.path === "Util/foreign.js"));
assert.ok(emitted.files.some((file) => !file.path.includes("/")), "exercise runtime map omission");
const packageUri = "file:///packages/maybe/src/Data/Maybe.purs";
const packageGenerated = request("iris/generated", { uri: packageUri });
assert.equal(packageGenerated.status, "generated");
assert.deepEqual(packageGenerated.map.sources, [packageUri]);
assert.deepEqual(emitted.files.find((file) => file.path === packageGenerated.path).map, packageGenerated.map);
const output = join(root, "playground/.cache/emit");
rmSync(output, { recursive: true, force: true });
for (const file of emitted.files) {
  mkdirSync(dirname(join(output, file.path)), { recursive: true });
  writeFileSync(join(output, file.path), file.text);
}
writeFileSync(join(output, "package.json"), '{ "type": "module" }\n');
const logged = [];
const log = console.log;
console.log = (...values) => logged.push(values.join(" "));
try {
  (await import(join(output, "Main/index.js"))).main();
  await new Promise((resolve) => setTimeout(resolve, 100));
} finally {
  console.log = log;
}
assert.deepEqual(logged, ["SUM: 152", "4"]);

notify("textDocument/didClose", { textDocument: { uri: PROJECT + "src/Util.purs" } });
const removed = drainDiagnostics();
assert.ok(errors(removed.get(main)).length > 0, "Main should report the missing Util module");
const failed = request("iris/emit", {});
assert.equal(failed.status, "failed");
assert.ok(failed.errors.some((error) => error.uri === main));
const missingImport = request("iris/generated", { uri: main });
assert.equal(missingImport.status, "failed");
assert.ok(missingImport.errors.some((error) => error.uri === main));
open("src/Util.purs", UTIL);
assert.deepEqual(errors(drainDiagnostics().get(main)), []);

const matches = request("iris/searchType", { signature: "Int -> Int" });
const double = matches.find((match) => match.name === "Util.double");
assert.equal(double?.rank, "exact");
assert.equal(double.signature, "Util.double :: Int -> Int");
assert.equal(double.location.uri, PROJECT + "src/Util.purs");
const byType = request("workspace/symbol", { query: ":: String -> Effect Unit" });
assert.ok(byType.some((symbol) => symbol.name === "Effect.Console.log"));
const searchId = nextId++;
const invalidSearch = JSON.parse(server.handle(JSON.stringify({
  jsonrpc: "2.0", id: searchId, method: "iris/searchType", params: { signature: "Int ->" },
}))).find((message) => message.id === searchId);
assert.equal(invalidSearch.error?.code, -32602);

const additions = await fetchPackages(
  resolveClosure(index, ["now"]).filter(({ name }) => name === "now" || !closure.some((entry) => entry.name === name)),
);
const changePackages = (added, removed) => {
  request("iris/changePackages", { added, removed });
  return drainDiagnostics();
};
changePackages([], ["now"]);
const shadow = PROJECT + "src/Shadow.purs";
const importer = PROJECT + "src/Importer.purs";
const nowUri = "file:///packages/now/src/Effect/Now.purs";
open("src/Shadow.purs", "module Effect.Now where\n\nnow :: Int\nnow = 1\n");
open("src/Importer.purs", "module Importer where\n\nimport Effect.Now (nowDateTime)\n\nclock = nowDateTime\n");
assert.ok(errors(drainDiagnostics().get(importer)).length > 0, "the project's Effect.Now has no nowDateTime");
const added = await time("iris/changePackages", () => changePackages(additions, []));
assert.deepEqual(errors(added.get(importer)), [], "an added package's module should win over a project module");
assert.ok(errors(added.get(shadow)).length > 0, "the project module should be reported as a duplicate");
assert.match(server.readSource(nowUri), /module Effect\.Now/);
const dropped = changePackages([], additions.map(({ name }) => name));
assert.ok(errors(dropped.get(importer)).length > 0, "a removed package's module should no longer resolve");
assert.deepEqual(errors(dropped.get(shadow)), []);
assert.equal(server.readSource(nowUri), undefined);
notify("textDocument/didClose", { textDocument: { uri: shadow } });
notify("textDocument/didClose", { textDocument: { uri: importer } });

if (stress) {
  const uri = PROJECT + "src/Typing.purs";
  const text = MAIN.replace("module Main", "module Typing");
  notify("textDocument/didOpen", { textDocument: { uri, languageId: "purescript", version: 1, text: "" } });
  let line = 0;
  let character = 0;
  let requests = 0;
  await time(`Typing ${text.length} characters`, () => {
    for (let index = 0; index < text.length; index++) {
      const char = text[index];
      const at = { line, character };
      notify("textDocument/didChange", {
        textDocument: { uri, version: index + 2 },
        contentChanges: [{ range: { start: at, end: at }, text: char }],
      });
      if (char === "\n") {
        line++;
        character = 0;
      } else {
        character += char.length;
      }
      const cursor = { textDocument: { uri }, position: { line, character } };
      request("textDocument/hover", cursor);
      request("textDocument/completion", cursor);
      requests += 2;
      if (index % 8 === 0) drainDiagnostics();
    }
  });
  const final = drainDiagnostics();
  assert.deepEqual(errors(final.get(uri)), [], "the fully typed module should check");
  console.log(`Stress: ${text.length} edits and ${requests} requests without a panic`);
}

const memory = exports.memory.buffer.byteLength;
const wasmBytes = module.byteLength;
console.log("");
for (const [label, ms] of timings) console.log(`${label.padEnd(36)} ${ms.toFixed(1).padStart(8)} ms`);
console.log(`${"WASM memory after iris/setPackages".padEnd(36)} ${(packagesMemory / 1024 / 1024).toFixed(1).padStart(8)} MiB`);
console.log(`${"WASM memory".padEnd(36)} ${(memory / 1024 / 1024).toFixed(1).padStart(8)} MiB`);
console.log(`${"Module size".padEnd(36)} ${(wasmBytes / 1024).toFixed(0).padStart(8)} KiB`);
console.log("\nAll checks passed.");
