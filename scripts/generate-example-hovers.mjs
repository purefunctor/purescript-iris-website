import { execFileSync, spawn } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
import { tokenizeImpl } from "#src/Website/Components/CodeBlock.js";

const rootUri = pathToFileURL(process.cwd()).href;
const directory = "src/Website/Landing/Example";
const server = spawn("iris", ["lsp", "--stdio"], { stdio: ["pipe", "pipe", "inherit"] });
let id = 0;

function send(message) {
  const body = JSON.stringify({ jsonrpc: "2.0", ...message });
  server.stdin.write(`Content-Length: ${Buffer.byteLength(body)}\r\n\r\n${body}`);
}

async function* messages() {
  let buffer = Buffer.alloc(0);
  for await (const chunk of server.stdout) {
    buffer = Buffer.concat([buffer, chunk]);
    while (buffer.includes("\r\n\r\n")) {
      const start = buffer.indexOf("\r\n\r\n") + 4;
      const end = start + Number(buffer.toString("utf8", 0, start).match(/Content-Length: (\d+)/i)[1]);
      if (buffer.length < end) break;
      yield JSON.parse(buffer.toString("utf8", start, end));
      buffer = buffer.subarray(end);
    }
  }
}

const responses = messages();
async function request(method, params) {
  send({ method, params, id: ++id });
  for (;;) {
    const { value, done } = await responses.next();
    if (done) throw new Error(`Iris stopped during ${method}`);
    if (value.method && value.id != null) send({ id: value.id, result: null });
    if (value.method || value.id !== id) continue;
    if (value.error) throw new Error(value.error.message);
    return value.result;
  }
}

async function collect(uri, text, include) {
  send({ method: "textDocument/didOpen", params: { textDocument: { uri, languageId: "purescript", version: 1, text } } });
  const lines = {};
  for (const [line, tokens] of tokenizeImpl("purescript")(text).entries()) {
    let character = 0;
    for (const [index, token] of tokens.entries()) {
      const position = { line, character };
      character += token.text.length;
      if (!include(token.text)) continue;
      const hover = await request("textDocument/hover", { textDocument: { uri }, position });
      const type = hover?.contents.value.match(/^```purescript\n([\s\S]+?)\n```/)?.[1];
      if (type && !type.startsWith("module ")) (lines[line] ??= {})[index] = type;
    }
  }
  if (!Object.keys(lines).length) throw new Error(`No types for ${uri}`);
  return lines;
}

try {
  await request("initialize", { processId: process.pid, rootUri, capabilities: { textDocument: { hover: { contentFormat: ["markdown"] } } } });
  send({ method: "initialized", params: {} });
  const docs = "src/Website/Documentation";
  const page = readFileSync(`${docs}/StyleX.purs`, "utf8");
  const snippets = Array.from(page.matchAll(/source\s+"""([\s\S]*?)"""/g), match => match[1]);
  const lines = await collect(pathToFileURL("src/Label.purs").href, snippets.join("\n\n"),
    text => /^[a-z]/.test(text));
  const blocks = {};
  let offset = 0;
  for (const snippet of snippets) {
    const block = {};
    const count = snippet.split("\n").length;
    for (let line = 0; line < count; line++) {
      const hints = lines[offset + line];
      if (!hints) continue;
      for (const [index, type] of Object.entries(hints)) {
        hints[index] = type
          .replaceAll("{ className :: String }", "Props")
          .replaceAll("{ className :: String, style :: InlineStyle }", "DynamicProps");
      }
      block[line] = hints;
    }
    blocks[snippet] = block;
    offset += count + 1;
  }
  writeFileSync(`${docs}/stylex-hovers.json`, JSON.stringify(blocks, null, 2) + "\n");

  const hints = {};
  for (const file of readdirSync(directory).filter(name => name.endsWith(".purs") && name !== "Route.purs")) {
    const path = `${directory}/${file}`;
    const uri = pathToFileURL(path).href;
    const text = file === "Agent.purs" || file === "Handler.purs"
      ? execFileSync("iris", ["format", "--width", "64", "--file", path], { encoding: "utf8" })
      : readFileSync(path, "utf8");
    const lines = await collect(uri, text, token => token.trim() &&
      !["=", ":", "::", "->", "|", ",", ")", "}"].includes(token.trim()));
    hints[file] = { source: text, lines };
    if (file === "Handler.purs") {
      const source = text.split("\n");
      const branches = {};
      for (const callback of ["reply", "start", "succeed", "fail"]) {
        const line = source.findIndex(line => line.includes(`-> chat.${callback} `));
        if (line === -1) throw new Error(`Missing chat.${callback} branch`);
        branches[callback] = line + 1;
      }
      hints[file].branches = branches;
      const reply = branches.reply - 1;
      source[reply] = source[reply].replace(/^(\s*)/, "$1-- ");
      const incomplete = source.join("\n");
      send({ method: "textDocument/didChange", params: { textDocument: { uri, version: 2 }, contentChanges: [{ text: incomplete }] } });
      send({ method: "textDocument/didSave", params: { textDocument: { uri } } });
      for (;;) {
        const { value, done } = await responses.next();
        if (done) throw new Error("Iris stopped before reporting the missing pattern");
        if (value.method !== "textDocument/publishDiagnostics" || value.params.uri !== uri || value.params.version === 1) continue;
        const warning = value.params.diagnostics.find(d => d.code === "MissingPatterns" && d.severity === 2);
        if (!warning) throw new Error(JSON.stringify(value.params));
        hints[file].incomplete = incomplete;
        const { line, character } = warning.range.start;
        const token = tokenizeImpl("purescript")(source[line].slice(0, character))[0].length;
        hints[file].warning = { message: warning.message, line: line + 1, token };
        break;
      }
    }
  }
  writeFileSync(`${directory}/hovers.json`, JSON.stringify(hints, null, 2) + "\n");
} finally {
  server.kill();
}
