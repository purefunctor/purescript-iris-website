import { useState } from "react";
import { Button } from "react-aria-components/Button";
import { Tooltip, TooltipTrigger } from "react-aria-components/Tooltip";
import hovers from "#src/Website/Landing/Example/hovers.json";

function move(event) {
  if (event.key !== "ArrowRight" && event.key !== "ArrowLeft") return;
  event.preventDefault();
  const tokens = Array.from(event.currentTarget.closest("code").querySelectorAll("button"));
  const index = tokens.indexOf(event.currentTarget);
  tokens[index + (event.key === "ArrowRight" ? 1 : -1)]?.focus();
}

function TypeHint({ text, type, binding, tooltip, first }) {
  const [open, setOpen] = useState(false);
  return (
    <TooltipTrigger delay={100} closeDelay={0} isOpen={open} onOpenChange={setOpen}>
      <Button
        className={binding}
        excludeFromTabOrder={!first}
        onKeyDown={move}
        onMouseEnter={() => setOpen(true)}
        onMouseLeave={() => setOpen(false)}
        onFocus={() => setOpen(true)}
        onPress={() => setOpen(true)}
        onBlur={() => setOpen(false)}
      >
        {text}
      </Button>
      <Tooltip className={tooltip} placement="top start" offset={5}>{type}</Tooltip>
    </TooltipTrigger>
  );
}

export const renderHint = binding => tooltip => file => source => line => index => text => {
  const snapshot = hovers[file];
  if (snapshot.source !== source && snapshot.incomplete !== source) return text;
  if (source === snapshot.incomplete && line === snapshot.branches.reply - 1) return text;
  const lines = snapshot.lines;
  const type = lines?.[line]?.[index];
  if (!type) return text;
  const first = line === Number(Object.keys(lines)[0]) && index === Number(Object.keys(lines[line])[0]);
  return <TypeHint key={file} {...{ binding, tooltip, text, type, first }} />;
};
