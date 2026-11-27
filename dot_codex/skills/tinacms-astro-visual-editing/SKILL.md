---
name: tinacms-astro-visual-editing
description: Implement, migrate, audit, or debug TinaCMS visual editing in Astro projects using generated Tina queries, React islands, useTina, tinaField, rich-text rendering, global content, and iframe-only hydration. Use for TinaCMS setup in Astro, making all visible website copy editable, fixing empty or non-live data-tina-field annotations, replacing custom preview bridges, or reviewing an existing Astro/Tina integration.
---

# TinaCMS Astro Visual Editing

Implement visual editing through Tina's live React data flow while preserving Astro's static rendering and the project's existing design.

## Start from evidence

1. Inspect `AGENTS.md`, the package manager, framework versions, Tina config, generated client, content model, routes, layouts, and existing islands.
2. If the user names a working reference repository, inspect its Tina config, Astro query templates, React editing components, and hydration directive before designing anything. Treat that implementation as the primary architectural constraint.
3. Fetch current TinaCMS and Astro documentation with the project's required documentation tool. If documentation is unavailable, inspect installed package types/source and state that limitation; do not guess APIs.
4. Preserve unrelated changes and existing visual structure.

## Use the required architecture

Follow this flow for every visually editable document:

1. Query with the generated Tina client in the Astro frontmatter.
2. Pass exactly `{ query, variables, data }` to a React component.
3. Hydrate the component with `client:tina` or the project's equivalent iframe-only directive.
4. Call `useTina()` inside that React component.
5. Render from the returned live `data`, never from a parallel static copy.
6. Call `tinaField()` on objects from that live data and attach the result directly to the rendered element.

Read [references/patterns.md](references/patterns.md) before implementing or reviewing code. It contains the canonical templates, multiple-document pattern, rich-text pattern, and validation checklist.

## Model all public copy

Inventory visible and accessibility text before changing pages:

- headings, paragraphs, labels, buttons, navigation, cards, notices, and footers;
- image alternative text and relevant ARIA labels;
- dates, link labels, contact details, and repeated list items;
- per-document rich text;
- global/shared copy;
- SEO titles and descriptions, while recognizing that metadata is form-editable rather than visually clickable.

Group copy into stable page and site-setting documents. Use objects and lists that mirror the UI hierarchy. Add Tina `ui.router` routes for preview navigation. Do not duplicate the same editable source across page JSON, component constants, and content collections.

## Keep document ownership explicit

For one page backed by multiple Tina documents, preserve one query bundle per document. Call `useTina()` once for each bundle, preferably in a child component representing that document. Never merge separately editable documents into an untraceable plain object before calling `tinaField()`.

Use Tina rich-text fields for authored article bodies. Render them with `TinaMarkdown` and apply `tinaField(document, "body")` to the rich-text container.

## Avoid known failure modes

Never:

- call a custom `tinaField()` path builder during Astro rendering;
- serialize dotted field paths and replace them later with a DOM effect;
- mirror edits into server-rendered HTML with `querySelectorAll`, `textContent`, or attribute mutation;
- call `tinaField()` on data that did not come from the corresponding `useTina()` result;
- mount a null React bridge while leaving the editable markup in Astro;
- use `client:load` everywhere when editing is only needed inside Tina's iframe;
- claim visual editing works merely because the Tina sidebar form can edit a document.

If field IDs are empty, inspect data provenance first. The usual cause is that `tinaField()` ran outside the live `useTina()` data path.

## Preserve rendering and behavior

Port existing markup into React without changing class names, hierarchy, anchors, accessibility behavior, or content ordering. Use normal React attributes (`className`, `dateTime`, `tabIndex`). Pass resolved Astro asset URLs into React when Astro's image pipeline owns an asset. Do not turn a CMS migration into an unsolicited redesign.

## Validate completion

Run the project's formatter, typecheck, lint, Tina build, and production build. Then verify:

- every expected route builds;
- every editable React island uses the Tina-only directive;
- generated HTML contains non-empty, real `data-tina-field` IDs;
- IDs name the expected collection and nested field;
- no custom bridge/path-builder code remains;
- public pages do not hydrate Tina editing components outside an iframe;
- edits update the preview without a refresh;
- navigation and rich text remain functional.

Report any remaining limitation, warning, or field that is intentionally form-only.

