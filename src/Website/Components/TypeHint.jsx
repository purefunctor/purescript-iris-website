import { memo, useState } from "react";
import { Button } from "react-aria-components/Button";
import { Tooltip, TooltipTrigger } from "react-aria-components/Tooltip";

function move(event) {
  if (event.key !== "ArrowRight" && event.key !== "ArrowLeft") return;
  event.preventDefault();
  const tokens = Array.from(event.currentTarget.closest("code").querySelectorAll("button"));
  const index = tokens.indexOf(event.currentTarget);
  tokens[index + (event.key === "ArrowRight" ? 1 : -1)]?.focus();
}

const TypeHint = memo(function TypeHint({ text, type, binding, tooltip, first }) {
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
});

export const renderImpl = binding => tooltip => lines => {
  const firstLine = Number(Object.keys(lines)[0]);
  const firstIndex = Number(Object.keys(lines[firstLine] ?? {})[0]);
  return line => index => text => {
    const type = lines[line]?.[index];
    if (!type) return text;
    const first = line === firstLine && index === firstIndex;
    return <TypeHint key={type} {...{ binding, tooltip, text, type, first }} />;
  };
};
