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
const definition = (source, prefix) => source.split(/\r?\n\r?\n/).find(part => part.startsWith(prefix));
export const logSource = definition(consoleJS, "export const log =");
export const intDivSource = definition(runtimeJS, "export function intDiv(");
export { renderHint } from "#src/Website/Landing/TypeHint.jsx";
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

export const enableCopyEditing = () => {
  if (!import.meta.env.DEV || !new URLSearchParams(window.location.search).has("edit")) return () => {};
  document.designMode = "on";
  document.documentElement.spellcheck = false;
  return () => {
    document.designMode = "off";
  };
};
