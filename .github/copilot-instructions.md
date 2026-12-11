# Project Context & Rules (`pacea` Catalogue)

This repository is a Quarto book (`_quarto.yml`) documenting datasets and functions from the `pacea` R package using R Markdown (`.Rmd`) chapters.

## Repository Structure & Generated Files
- **Source files:** Chapters live in `chapters/` (see `chapters/_chapter_template.Rmd` for conventions). Bibliography files are `book.bib` and `packages.bib`.
- **Generated output:** Treat `docs/` and `_freeze/` as build artifacts. Never edit them directly or overwrite existing user changes inside them.
- **Caching:** The project uses `freeze: auto`. Remember that cached outputs may be stale until a chapter is explicitly re-rendered.

## Scientific & Citation Standards
- Ground all claims, object names, fields, units, and spatial/temporal coverage strictly in `pacea` documentation or verified primary scientific sources.
- Never invent facts, numbers, URLs, or BibTeX entries. Flag missing evidence or uncertainty clearly.
- Reuse existing citation keys from `book.bib` and `packages.bib` whenever available.

## Rendering & Safety Guardrails
- Keep changes minimal and scoped strictly to the requested chapter or task.
- Do not run a full book build (`quarto render`) or install R packages without explicit user permission.
- Do not run any targeted renders without explicit user permission.
- Validate changes using targeted renders only (e.g., `quarto render chapters/chapter-name.Rmd`).
