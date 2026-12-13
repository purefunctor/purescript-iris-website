import hello from "#src/Website/Landing/Example/Hello.purs?raw";
import helloJS from "#output/Website.Landing.Example.Hello/index.js?raw";
import consoleJS from "#output/Effect.Console/foreign.js?raw";
import nonZero from "#src/Website/Landing/Example/NonZero.purs?raw";
import nonZeroJS from "#output/Website.Landing.Example.NonZero/index.js?raw";
import runtimeJS from "#output/runtime.js?raw";
import point from "#src/Website/Landing/Example/Point.purs?raw";
import pointJS from "#output/Website.Landing.Example.Point/index.js?raw";
import factorial from "#src/Website/Landing/Example/Factorial.purs?raw";
import factorialJS from "#output/Website.Landing.Example.Factorial/index.js?raw";
import hovers from "#src/Website/Landing/Example/hovers.json";
export const handlerExample = hovers["Handler.purs"];
export const agentSource = hovers["Agent.purs"].source;
const definition = (source, prefix) => source.split(/\r?\n\r?\n/).find(part => part.startsWith(prefix));
export const logSource = definition(consoleJS, "export const log =");
export const intDivSource = definition(runtimeJS, "export function intDiv(");
export { default as chatScroll } from "simplebar-react";
export const hintLines = file => source => {
  const snapshot = hovers[file];
  if (source === snapshot.source) return snapshot.lines;
  if (source !== snapshot.incomplete) return {};
  const lines = { ...snapshot.lines };
  delete lines[snapshot.branches.reply - 1];
  return lines;
};
export { default as healthSource } from "#src/Website/Landing/Example/Health.purs?raw";

const compiled = (source, output) => ({
  source,
  output: output.replace(/\n\/\/# sourceMappingURL=.*\n?$/, "\n"),
});
export const examples = {
  hello: compiled(hello, helloJS),
  nonZero: compiled(nonZero, nonZeroJS),
  point: compiled(point, pointJS),
  factorial: compiled(factorial, factorialJS),
};

export const observeChat = ref => () => {
  const log = ref.current.querySelector('[role="log"]');
  const pane = log.closest('.simplebar-content-wrapper');
  const update = () => {
    pane.toggleAttribute('data-above', pane.scrollTop > 1);
    pane.toggleAttribute('data-below', pane.scrollTop + pane.clientHeight < pane.scrollHeight - 1);
  };
  const reveal = ({ target }) => {
    if (!target.open) return;
    const row = target.getBoundingClientRect();
    const frame = pane.getBoundingClientRect();
    pane.scrollTop += Math.min(row.top - frame.top - 16, Math.max(0, row.bottom - frame.bottom + 16));
  };
  const observer = new ResizeObserver(update);
  observer.observe(log);
  observer.observe(pane);
  pane.addEventListener('scroll', update);
  log.addEventListener('toggle', reveal, true);
  return () => {
    observer.disconnect();
    pane.removeEventListener('scroll', update);
    log.removeEventListener('toggle', reveal, true);
  };
};

export const followChat = ref => () => {
  const pane = ref.current.querySelector('.simplebar-content-wrapper');
  pane.scrollTop = pane.scrollHeight;
};

export const autoplay = ref => steps => previewActions => () => {
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  if (reduced.matches || !steps.length) return () => {};
  const panel = ref.current;
  const section = panel.closest("section");
  const pane = panel.querySelector(".simplebar-content-wrapper");
  const message = section.querySelector('[data-comment-marker]').parentElement;
  let previewTimer;
  let showing = false;
  const restore = () => {
    clearTimeout(previewTimer);
    if (showing) previewActions.restore();
    showing = false;
  };
  const preview = new IntersectionObserver(([entry]) => {
    clearTimeout(previewTimer);
    if (!entry.isIntersecting) return;
    previewTimer = setTimeout(() => {
      preview.disconnect();
      clearTimeout(timer);
      showing = true;
      previewActions.comment();
      previewTimer = setTimeout(() => {
        previewActions.warn();
        previewTimer = setTimeout(() => {
          restore();
          if (playing) timer = setTimeout(tick, 1500);
        }, 3200);
      }, 450);
    }, 1800);
  }, { rootMargin: "0px 0px -80px" });
  const onWheel = () => {
    if (pane.scrollHeight > pane.clientHeight) stop();
  };
  let timer;
  let position = 0;
  let playing = false;
  const tick = () => {
    steps[position++]();
    if (position === steps.length) return stop();
    timer = setTimeout(tick, 2200);
  };
  const observer = new IntersectionObserver(([entry]) => {
    clearTimeout(timer);
    playing = entry.intersectionRatio >= 0.6;
    if (playing && !showing) timer = setTimeout(tick, 1100);
  }, { threshold: 0.6 });
  const stop = () => {
    clearTimeout(timer);
    observer.disconnect();
    preview.disconnect();
    restore();
    section.removeEventListener("pointerdown", stop);
    section.removeEventListener("focusin", stop);
    section.removeEventListener("click", stop);
    pane.removeEventListener("wheel", onWheel);
    reduced.removeEventListener("change", stop);
  };
  preview.observe(message);
  observer.observe(panel);
  section.addEventListener("pointerdown", stop);
  section.addEventListener("focusin", stop);
  section.addEventListener("click", stop);
  pane.addEventListener("wheel", onWheel, { passive: true });
  reduced.addEventListener("change", stop);
  return stop;
};

export const enableCopyEditing = () => {
  if (!import.meta.env.DEV || !new URLSearchParams(window.location.search).has("edit")) return () => {};
  document.designMode = "on";
  document.documentElement.spellcheck = false;
  return () => {
    document.designMode = "off";
  };
};
