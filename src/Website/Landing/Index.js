export const enableCopyEditing = () => {
  if (!import.meta.env.DEV || !new URLSearchParams(window.location.search).has("edit")) return () => {};
  document.designMode = "on";
  document.documentElement.spellcheck = false;
  return () => {
    document.designMode = "off";
  };
};
