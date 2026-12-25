
import index from "../packages/index.json";
import { archiveUrl, CONCURRENT_DOWNLOADS, mapConcurrently, unpackPackage } from "../packages/registry.js";
import { MockServer } from "./mock-server.js";

const CACHE = "iris-playground-registry-v1";
const SERVER_BASE = "/playground/language-server/";
const REQUEST_CANCELLED = -32800;
const MEMORY_GROWTH_LIMIT = 192 * 1024 * 1024;

let server;
let packages;
let active;
let held = null;
let memoryLimit;
let crashed = false;
const queue = [];
let draining = false;
let idle;

self.onmessage = async ({ data }) => {
  switch (data.type) {
    case "start":
      return start(data.server, data.packages);
    case "lsp":
      queue.push(data.message);
      return schedule();
    case "hold":
      drain();
      held = {};
      return;
    case "release":
      held = null;
      return schedule();
    case "packages":
      return changePackages(data.names);
    case "read":
      return self.postMessage({ type: "read", id: data.id, text: readSource(data.uri) });
  }
};

async function start(preference, names) {
  try {
    const cache = await caches.open(CACHE).catch(() => null);
    const [iris, downloaded] = await Promise.all([
      preference === "mock" ? null : loadIris(),
      downloadPackages(cache, names),
    ]);
    packages = downloaded;
    active = names;
    server = iris ?? new MockServer();
    self.postMessage({
      type: "started",
      server: { kind: iris ? "iris" : "mock", version: iris?.version ?? null, revision: iris?.revision ?? null },
    });
    schedule();
  } catch (error) {
    self.postMessage({ type: "failed", error: error.message ?? String(error) });
  }
}

async function loadIris() {
  const response = await fetch(`${SERVER_BASE}manifest.json`, { cache: "no-cache" });
  const type = response.headers.get("content-type") ?? "";
  if (!response.ok || !type.includes("json")) return null;
  const manifest = await response.json();
  const bindings = await import(/* @vite-ignore */ `${SERVER_BASE}language_server.js`);
  const { memory } = await bindings.default({ module_or_path: `${SERVER_BASE}language_server_bg.wasm` });
  const instance = new bindings.LanguageServer();
  instance.memory = memory;
  instance.version = manifest.iris;
  instance.revision = manifest.revision;
  return instance;
}

function schedule() {
  if (draining || !server || crashed) return;
  draining = true;
  setTimeout(drain, 0);
}

function drain() {
  draining = false;
  if (crashed || held) return;
  clearTimeout(idle);
  const batch = queue.splice(0);
  const cancelled = new Set(
    batch.filter((message) => message.method === "$/cancelRequest").map((message) => message.params.id),
  );
  try {
    for (const message of batch) {
      if (message.method === "$/cancelRequest") continue;
      if (message.id !== undefined && cancelled.has(message.id)) {
        send({ jsonrpc: "2.0", id: message.id, error: { code: REQUEST_CANCELLED, message: "Request cancelled" } });
        continue;
      }
      for (const reply of JSON.parse(server.handle(JSON.stringify(message)))) send(reply);
      if (message.method === "initialized") handPackagesToServer();
    }
  } catch (error) {
    return fail(error);
  }
  idle = setTimeout(collectDiagnostics, 0);
}

function handPackagesToServer() {
  const params = { packages };
  packages = null;
  sendPackages("iris/setPackages", params);
  memoryLimit = server.memory?.buffer.byteLength + MEMORY_GROWTH_LIMIT;
}

async function changePackages(names) {
  const covered = held;
  try {
    drain();
    if (server.memory?.buffer.byteLength > memoryLimit) throw new Error("The language server needs a fresh heap");
    const cache = await caches.open(CACHE).catch(() => null);
    const added = await downloadPackages(cache, names.filter((name) => !active.includes(name)));
    if (crashed) return;
    sendPackages("iris/changePackages", { added, removed: active.filter((name) => !names.includes(name)) });
    active = names;
  } catch (error) {
    return self.postMessage({ type: "packagesChanged", error: String(error) });
  }
  self.postMessage({ type: "packagesChanged" });
  if (held === covered) held = null;
  schedule();
}

function sendPackages(method, params) {
  const message = { jsonrpc: "2.0", id: "packages", method, params };
  const [reply] = JSON.parse(server.handle(JSON.stringify(message)));
  if (reply?.error) throw new Error(`The language server rejected the packages: ${reply.error.message}`);
}

function collectDiagnostics() {
  if (crashed || held || queue.length > 0) return;
  try {
    const next = server.nextDiagnostics();
    if (next === undefined) return;
    send(JSON.parse(next));
  } catch (error) {
    return fail(error);
  }
  idle = setTimeout(collectDiagnostics, 0);
}

function send(message) {
  self.postMessage({ type: "lsp", message });
}

function fail(error) {
  crashed = true;
  self.postMessage({ type: "crashed", error: String(error?.stack ?? error) });
}

async function downloadPackages(cache, names) {
  const entries = names.map((name) => ({ name, ...index.packages[name] }));
  const total = entries.length;
  const totalBytes = entries.reduce((sum, entry) => sum + entry.bytes, 0);
  let loaded = 0;
  let bytes = 0;
  const report = () => self.postMessage({ type: "progress", loaded, total, bytes, totalBytes });
  report();
  return mapConcurrently(entries, CONCURRENT_DOWNLOADS, async (entry) => {
    const files = await loadPackage(cache, entry);
    loaded += 1;
    bytes += entry.bytes;
    report();
    return { name: entry.name, files };
  });
}

async function loadPackage(cache, entry) {
  const url = archiveUrl(entry);
  const cached = await cache?.match(url).catch(() => undefined);
  const archive = cached ? await cached.arrayBuffer() : await fetchWithRetry(url);
  try {
    const files = await unpackPackage(entry, archive);
    if (!cached) await cache?.put(url, new Response(archive)).catch(() => {});
    return files;
  } catch (error) {
    if (cached) await cache?.delete(url).catch(() => {});
    throw error;
  }
}

async function fetchWithRetry(url) {
  let lastError;
  for (let attempt = 0; attempt < 3; attempt++) {
    try {
      const response = await fetch(url, {
        mode: "cors",
        credentials: "omit",
        signal: AbortSignal.timeout(20_000),
      });
      if (!response.ok) throw new Error(`${url} returned ${response.status}`);
      return await response.arrayBuffer();
    } catch (error) {
      lastError = error;
      await new Promise((resolve) => setTimeout(resolve, 500 * 2 ** attempt));
    }
  }
  throw new Error(`Could not download ${url}: ${lastError.message}`);
}

function readSource(uri) {
  if (crashed) return null;
  try {
    return server?.readSource(uri) ?? null;
  } catch (error) {
    fail(error);
    return null;
  }
}
