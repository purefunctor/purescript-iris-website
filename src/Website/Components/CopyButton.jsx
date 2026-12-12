import { useEffect, useState } from "react";
import { Button } from "react-aria-components/Button";
import { Tooltip, TooltipTrigger } from "react-aria-components/Tooltip";
import CheckIcon from "~icons/lucide/check";
import CopyIcon from "~icons/lucide/copy";

async function copyToClipboard(text, fallbackClassName) {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    const textarea = document.createElement("textarea");
    textarea.value = text;
    textarea.readOnly = true;
    textarea.className = fallbackClassName;
    document.body.append(textarea);
    textarea.select();
    const copied = document.execCommand("copy");
    textarea.remove();
    return copied;
  }
}

export function copyButtonImpl({ className, copiedClassName, fallbackClassName, label, text, tooltipClassName, placement }) {
  const [confirmation, setConfirmation] = useState(null);

  useEffect(() => {
    if (!confirmation) return undefined;
    const timeout = window.setTimeout(() => setConfirmation(null), 1400);
    return () => window.clearTimeout(timeout);
  }, [confirmation]);

  const copy = async ({ target }) => {
    if (!await copyToClipboard(text, fallbackClassName)) return;
    const space = document.documentElement.clientWidth - target.getBoundingClientRect().right;
    setConfirmation(placement === "right" && space < 88 ? "top end" : placement);
  };

  return (
    <TooltipTrigger isOpen={!!confirmation}>
      <Button
        aria-label={label}
        className={confirmation ? copiedClassName : className}
        onBlur={() => setConfirmation(null)}
        onPress={copy}
      >
        {confirmation ? <CheckIcon aria-hidden="true" focusable="false" /> : <CopyIcon aria-hidden="true" focusable="false" />}
      </Button>
      <Tooltip className={tooltipClassName} offset={8} placement={confirmation ?? placement}>Copied</Tooltip>
    </TooltipTrigger>
  );
}
