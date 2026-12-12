const cancel = screen => screen.getAnimations({ subtree: true }).forEach(animation => animation.cancel());

export const replay = ref => () => {
  const screen = ref.current;
  cancel(screen);
  let delay = 0;
  const reveal = (node, duration) => {
    node.animate({ opacity: [0, 1] }, { delay, duration, fill: "backwards" });
    delay += duration;
  };
  for (const row of screen.children) {
    const [line, answer] = row.children;
    if (!line) {
      reveal(row, 60);
      break;
    }
    const [prompt, command] = line.children;
    reveal(prompt, 60);
    for (const char of command.children) {
      char.animate({ backgroundColor: ["#ff97ce", "transparent"] }, { delay, duration: 75 });
      reveal(char, 21);
    }
    delay += 180;
    reveal(answer, 120);
    delay += 360;
  }
};

export const observe = ref => () => {
  const screen = ref.current;
  const reduced = matchMedia("(prefers-reduced-motion: reduce)");
  if (reduced.matches) return () => {};
  const observer = new IntersectionObserver(([entry]) => {
    if (!entry.isIntersecting) return;
    observer.disconnect();
    replay(ref)();
  });
  observer.observe(screen);
  const stop = () => {
    observer.disconnect();
    cancel(screen);
    reduced.removeEventListener("change", stop);
  };
  reduced.addEventListener("change", stop);
  return stop;
};
