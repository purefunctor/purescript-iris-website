export const virtualModules = (name: string, modules: Map<string, string>) => ({
  name,
  resolveId: (id: string) => (modules.has(id) ? id : null),
  load: (id: string) => modules.get(id) ?? null,
});
