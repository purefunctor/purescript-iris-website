import { decodeProject, loadSavedProject } from "./storage.js";
import { TEMPLATES } from "./templates.js";

const SIDEBAR_OVERLAYS_EDITOR = "(max-width: 720px)";
export const SIDEBAR_WIDTH_STORAGE_KEY = "iris-playground-sidebar-width";
export const PANEL_SIZE_STORAGE_KEY = "iris-playground-panel-size";
export const CONSOLE_HEIGHT_STORAGE_KEY = "iris-playground-console-height";

export async function openProject(embedded) {
  const shared = await decodeProject(location.hash).catch(() => null);
  const saved = embedded ? null : loadSavedProject();
  const savesToLink = !!shared && !!saved && !sameFiles(shared, saved);
  const project = shared ?? saved ?? { files: TEMPLATES[0].files, template: TEMPLATES[0].id };
  const sidebarOverlaysEditor = embedded ? "all" : SIDEBAR_OVERLAYS_EDITOR;

  const paths = project.files.map(({ path }) => path);
  const listed = (project.open ?? paths).filter((path) => paths.includes(path));
  const open = embedded && listed.length === 0 ? [paths.includes("src/Main.purs") ? "src/Main.purs" : paths[0]] : listed;
  const active = open.includes(project.active) ? project.active : open[0] ?? null;
  const preference = (action) => (embedded ? null : ifStorageAvailable(action));
  const panelSize = preference(() => JSON.parse(localStorage.getItem(PANEL_SIZE_STORAGE_KEY))) ?? {};
  const state = {
    phase: "loading",
    preview: null,
    files: paths.map((path) => ({ path, errors: 0, warnings: 0 })),
    open,
    active,
    viewing: null,
    sidebar: !matchMedia(sidebarOverlaysEditor).matches,
    sidebarWidth: Number(preference(() => localStorage.getItem(SIDEBAR_WIDTH_STORAGE_KEY))) || 240,
    panel: true,
    panelWidth: Number(panelSize.width) || 380,
    panelHeight: Number(panelSize.height) || Math.round(innerHeight * 0.4),
    panelTab: "output",
    console: true,
    consoleHeight: Number(preference(() => localStorage.getItem(CONSOLE_HEIGHT_STORAGE_KEY))) || 0,
    server: { kind: null, version: null, revision: null, status: "starting", message: null },
    packages: { available: [], active: 0, packageSet: null, loaded: 0, total: 0, bytes: 0, totalBytes: 0 },
    run: { status: "idle", lines: [], view: false },
    sourceMaps: true,
    outputStale: false,
    generated: { status: "idle", message: "Waiting for the language server…" },
    templates: TEMPLATES.map(({ id, name, description }) => ({ id, name, description })),
    shared: false,
    template: project.template ?? null,
  };
  return { project, savesToLink, sidebarOverlaysEditor, preference, state };
}

function sameFiles(left, right) {
  const key = ({ files }) => JSON.stringify(files.map(({ path, text }) => [path, text]));
  return key(left) === key(right);
}

function ifStorageAvailable(action) {
  try {
    return action();
  } catch {
    return null;
  }
}
