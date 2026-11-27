# Astro + TinaCMS visual-editing patterns

## Contents

1. Query bundle
2. Tina-only Astro directive
3. Astro route template
4. React editing component
5. Multiple Tina documents
6. Shared layout content
7. Rich text
8. Configuration checklist
9. Validation and diagnosis

## 1. Query bundle

Use one serializable bundle per Tina query:

```ts
export type TinaQueryProps<TData> = {
  query: string
  variables: Record<string, unknown>
  data: TData
}
```

Preserve the generated query, variables, and data together. `useTina()` needs all three.

## 2. Tina-only Astro directive

Register a custom client directive:

```js
/** @type {() => import("astro").AstroIntegration} */
export default () => ({
  name: "client:tina",
  hooks: {
    "astro:config:setup": ({ addClientDirective }) => {
      addClientDirective({
        name: "tina",
        entrypoint: "./astro-tina-directive/tina.js",
      })
    },
  },
})
```

Hydrate only within Tina's preview iframe:

```js
/** @type {import("astro").ClientDirective} */
export default async (load) => {
  try {
    if (window.self === window.top) return

    const hydrate = await load()
    await hydrate()
  } catch (error) {
    console.error("Unable to start Tina visual editing", error)
  }
}
```

Add the directive type:

```ts
import "astro"

declare module "astro" {
  interface AstroClientDirectives {
    "client:tina"?: boolean
  }
}
```

Register both React and the directive in `astro.config.*`. Keep a `~tina` alias pointing at `tina/__generated__` if the project uses that convention.

This prevents public-page hydration of the editing islands. The server-rendered HTML and serialized island props still exist, so describe the benefit accurately: no React/Tina hydration or component-bundle loading outside the iframe, not literally zero extra HTML.

## 3. Astro route template

Keep Astro responsible for querying, metadata, routing, and asset resolution:

```astro
---
import { EditablePage } from "@/components/tina/EditablePage"
import Layout from "@/layouts/Layout.astro"
import client from "~tina/client"

const result = await client.queries.page({ relativePath: "home.json" })
const page = {
  query: result.query,
  variables: result.variables,
  data: result.data,
}
const metadata = result.data.page.seo
---

<Layout title={metadata.title} description={metadata.description}>
  <EditablePage page={page} client:tina />
</Layout>
```

Do not render editable page copy in Astro and mount a separate bridge.

## 4. React editing component

Render directly from the data returned by `useTina()`:

```tsx
import { tinaField, useTina } from "tinacms/dist/react"
import type { PageQuery } from "~tina/types"
import type { TinaQueryProps } from "./types"

type Props = {
  page: TinaQueryProps<PageQuery>
}

export function EditablePage({ page }: Props) {
  const { data } = useTina(page)
  const content = data.page

  return (
    <section>
      <p data-tina-field={tinaField(content.hero, "eyebrow")}>
        {content.hero.eyebrow}
      </p>
      <h1 data-tina-field={tinaField(content.hero, "title")}>
        {content.hero.title}
      </h1>
      <a
        href={content.hero.link.href}
        data-tina-field={tinaField(content.hero.link, "href")}
      >
        <span data-tina-field={tinaField(content.hero.link, "label")}>
          {content.hero.link.label}
        </span>
      </a>
    </section>
  )
}
```

Attach the href field to the link and the label field to a nested text element so both remain selectable.

For object-list items, apply `tinaField(item, "field")`. For scalar lists, apply `tinaField(parent, "listField")` to rendered items; Tina edits the list field as a whole.

## 5. Multiple Tina documents

Query each document in Astro and keep each bundle separate:

```astro
---
const [pageResult, settingsResult, ...cardResults] = await Promise.all([
  client.queries.page({ relativePath: "home.json" }),
  client.queries.siteSettings({ relativePath: "settings.json" }),
  ...documents.map((document) =>
    client.queries.article({ relativePath: `${document.id}.md` }),
  ),
])

const cards = cardResults.map((result, index) => ({
  query: result.query,
  variables: result.variables,
  data: result.data,
  slug: documents[index].id,
  imageSrc: documents[index].data.heroImage.src,
}))
---
```

Call `useTina()` inside a child component for every card bundle:

```tsx
function EditableCard({ card }: { card: TinaQueryProps<ArticleQuery> }) {
  const { data } = useTina(card)
  const article = data.article

  return (
    <article>
      <h2 data-tina-field={tinaField(article, "title")}>
        {article.title}
      </h2>
    </article>
  )
}
```

This preserves document identity and live updates.

## 6. Shared layout content

Query global settings in the Astro layout. Render the header and footer as separate React islands because an Astro `<slot />` cannot be placed inside one React editing tree cleanly:

```astro
<SiteHeader settings={settingsQuery} pathname={Astro.url.pathname} client:tina />
<main id="content"><slot /></main>
<SiteFooter settings={settingsQuery} client:tina />
```

Each component calls `useTina(settings)` and applies `tinaField()` to its live settings data.

## 7. Rich text

```tsx
import { TinaMarkdown, type TinaMarkdownContent } from "tinacms/dist/rich-text"
import { tinaField, useTina } from "tinacms/dist/react"

export function ArticleBody({ article }: Props) {
  const { data } = useTina(article)
  const document = data.article

  return (
    <div className="prose" data-tina-field={tinaField(document, "body")}>
      <TinaMarkdown content={document.body as TinaMarkdownContent} />
    </div>
  )
}
```

Define the schema field as `rich-text`, with `isBody: true` when it represents a Markdown document body.

## 8. Configuration checklist

- Install compatible `tinacms`, `@tinacms/cli`, `@astrojs/react`, React, and Node types.
- Add the React and Tina directive integrations.
- Configure generated-client aliases in Vite and TypeScript.
- Define local authentication for local Tina development when appropriate.
- Configure `clientId`, `token`, and branch for hosted Tina.
- Set `build.publicFolder` and `build.outputFolder` consistently with Astro's public directory.
- Add collection `ui.router` functions for preview routes.
- Keep content paths and formats aligned with the files on disk.
- Use `image` fields for Tina-managed media; pass Astro-resolved URLs when existing content collections own imported assets.
- Provide development and production commands that generate Tina artifacts before Astro runs.
- Do not commit secrets.

## 9. Validation and diagnosis

Run the package manager's equivalents of:

```sh
bun run typecheck
bun run lint
bun run build
```

Inspect generated HTML:

```sh
rg 'data-tina-field=""' dist --glob '*.html'
rg -o 'data-tina-field="[^"]+"' dist --glob '*.html'
rg -l 'client="tina"' dist --glob '*.html'
```

Expected IDs resemble:

```text
siteSettings.header.links.0.label
homePage.hero.title
action.body
```

Also search source for forbidden bridge patterns:

```sh
rg 'prepareTinaData|TinaVisualBridge|querySelectorAll.*data-tina-field|data-tina-path' src
```

If IDs are empty or edits do not update:

1. Confirm the element is inside the React island.
2. Confirm the component calls `useTina()` with the matching query bundle.
3. Confirm the rendered object comes from `useTina().data`.
4. Confirm `tinaField()` receives that object and the schema field name.
5. Confirm the island hydrates inside the Tina iframe.
6. Confirm generated Tina artifacts match the current schema.
7. Confirm the preview route resolves to the document's page.

Do not solve these failures by mutating Astro-rendered DOM after hydration.
