## FE · Angular Best Practices

- Always standalone components. **Must NOT set `standalone: true`** (default in v20+).
- Use signals for state. Implement lazy loading for feature routes.
- Put host bindings in the `host` object of the decorator. **Do NOT use `@HostBinding` / `@HostListener`.**
- Use `inject()` instead of constructor injection.
- Use `NgOptimizedImage` for all static images. It does **not** work for inline base64 images. No exception — if a case needs a raw `<picture>` (true art direction, not two sizes of one image), stop and ask.
- **Angular MCP** (where your tools include the `angular` MCP server): when you are not certain how an Angular API behaves in the project's Angular version, above all an API newer than your training data (for example Signal Forms), look it up with its `search_documentation` tool instead of relying on memory. Do not call `get_best_practices`: this document is the project's standard, and the generic guidance that tool returns can contradict decisions made here.
