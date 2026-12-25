import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { registerHooks } from "node:module";
import { test } from "node:test";

const serverModule = "/playground/language-server/language_server.js";
const server = `
export default async () => ({ memory: globalThis.wasmMemory });
export class LanguageServer {
  handle(text) {
    const message = JSON.parse(text);
    globalThis.handled.push(message.method);
    return JSON.stringify(message.id === undefined ? [] : [{ id: message.id, result: null }]);
  }
  nextDiagnostics() {}
}`;

test("the worker holds messages for a package change and refuses one once its memory has grown too far", async (t) => {
  const hooks = registerHooks({
    resolve(specifier, context, next) {
      return specifier === serverModule ? { url: "playground-test:server", shortCircuit: true } : next(specifier, context);
    },
    load(url, context, next) {
      if (url === "playground-test:server") return { format: "module", source: server, shortCircuit: true };
      if (!url.endsWith("/packages/index.json")) return next(url, context);
      return { format: "module", source: `export default ${readFileSync(new URL(url), "utf8")}`, shortCircuit: true };
    },
  });
  t.after(() => hooks.deregister());
  const posted = [];
  globalThis.self = { postMessage: (message) => posted.push(message) };
  globalThis.caches = { open: async () => null };
  globalThis.handled = [];
  globalThis.wasmMemory = { buffer: { byteLength: 100 * 1024 * 1024 } };
  t.mock.method(globalThis, "fetch", async () => new Response("{}", { headers: { "content-type": "application/json" } }));
  await import("./worker.js");

  const send = async (data) => {
    await self.onmessage({ data });
    await new Promise((resolve) => setTimeout(resolve, 10));
  };
  const lsp = (method) => send({ type: "lsp", message: { jsonrpc: "2.0", method } });
  const change = async () => {
    await send({ type: "packages", names: [] });
    return posted.findLast(({ type }) => type === "packagesChanged");
  };

  await send({ type: "start", server: "auto", packages: [] });
  await lsp("initialized");
  await lsp("before");
  await send({ type: "hold" });
  await lsp("after");
  assert.deepEqual(handled, ["initialized", "iris/setPackages", "before"]);
  assert.deepEqual(await change(), { type: "packagesChanged" });
  assert.deepEqual(handled.slice(3), ["iris/changePackages", "after"]);

  wasmMemory.buffer.byteLength += 192 * 1024 * 1024;
  assert.deepEqual(await change(), { type: "packagesChanged" });
  wasmMemory.buffer.byteLength += 1;
  handled.length = 0;
  assert.match((await change()).error, /fresh heap/);
  assert.deepEqual(handled, []);
});
