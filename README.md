# GraphQL-Markdown + YARD demo

This project shows how to document a GraphQL schema with GraphQL-Markdown on a
[YARD](https://yardoc.org) site, next to the Ruby API docs of a gem.

The GraphQL pages are plain Markdown files. YARD renders them as *extra files*
(the same way it renders a README), and Ruby docstrings link to them with
YARD's `{file:...}` syntax.

## Quick start

Requirements: Node.js 22+, Ruby 3.2+ (`.ruby-version` pins 3.4) and Bundler.

```bash
bundle install
npm install
npm run dev
```

Open `http://localhost:8808/`.

## Project structure

```text
.
├── lib/                        # Ruby client (documented with YARD tags)
│   ├── demo_api.rb
│   └── demo_api/client.rb
├── docs/
│   ├── introduction.md         # YARD readme (site home page)
│   └── graphql/                # Generated GraphQL documentation
├── scripts/
│   ├── generate-docs.mjs       # GraphQL-Markdown runner
│   ├── formatter.mjs           # YARD preset + deprecation reason links
│   └── decorators.mjs          # `@deprecatedType` badge + notice
├── yard/
│   ├── kramdown_gfm.rb         # GFM Markdown (fenced code blocks)
│   ├── syntax_highlight.rb     # GraphQL + JSON highlighting
│   ├── navigation.rb           # page kinds for the sidebar and breadcrumb
│   └── templates/default/      # YARD template overrides (theme + sidebar)
├── tests/visual/site.spec.ts   # Playwright + Argos screenshots
├── .yardopts                   # YARD configuration: sources + extra files
├── Gemfile
└── package.json
```

## YARD formatter

`scripts/formatter.mjs` uses the
[`@graphql-markdown/formatters/yard`](https://github.com/graphql-markdown/graphql-markdown/blob/main/packages/formatters/src/yard/README.md)
preset, which writes Markdown that YARD renders as extra files: `# @title`
comments instead of front matter, links to `file.<name>.html` pages, `~~~`
fences, YARD `.note` badges and notices, and a `docs/graphql/index.md` page
that groups the pages by kind.

The preset uses the flat hierarchy: YARD names each page after its basename,
so the kind prefixes every file name (`queries-folder.md` and
`objects-folder.md`) and the `folder` query and the `Folder` object keep their
own pages. Link to a page from a Ruby docstring with
`{file:docs/graphql/objects-project.md Project}`.

On top of the preset, the formatter links the type names of deprecation
reasons ([recipe](https://graphql-markdown.dev/docs/customize/hooks#link-entities-in-deprecation-reasons)).

## YARD plugins (`yard/`)

`yard/kramdown_gfm.rb` renders Markdown with kramdown's GFM parser (tables,
and the `language-*` code classes that `yard/syntax_highlight.rb` uses to
highlight GraphQL and JSON). It also renames heading ids that match YARD's
layout ids: a `## Search` heading would get `id="search"`, which YARD hides on
wide screens.

`yard/navigation.rb` reads the kind of a page from its file name prefix, for
the sidebar groups and the breadcrumb.

These files are loaded with `--load` in `.yardopts`.

## Theme (`yard/templates/`)

The look comes from YARD template overrides, registered with `--template-path`
([YARD templates guide](https://rubydoc.info/gems/yard/file/docs/Templates.md)):

- `layout/html/setup.rb` adds `css/gqlmd.css` (zinc neutrals, Ruby red accent,
  light and dark), puts the docs list first and shows it in the sidebar on
  every page.
- `fulldoc/html/full_list_file.erb` turns YARD's flat file list into one
  navigation tree: Introduction, the GraphQL API grouped by kind (collapsible,
  with counts), and the Ruby client classes. It reuses YARD's class-tree
  markup, so search, toggles and the current-page highlight work unchanged.
- `fulldoc/html/css/gqlmd_list.css` styles that sidebar.
- `fulldoc/html/js/gqlmd.js` (added with `javascripts`) moves YARD's table of
  contents under the page title, as one line of section links.
- `fulldoc/html/full_list.erb` adds a placeholder to the sidebar search.
- `layout/html/setup.rb` also titles GraphQL pages by kind, like YARD's
  "Class: DemoApi::Client": the breadcrumb reads `Index » Object: ProjectEvent`.
- `layout/html/footer.erb` links back to GraphQL-Markdown.

Text colors meet WCAG AA (4.5:1) in light and dark mode; the Ruby red accent is
darkened to `#b42d27` for that.

`yard/syntax_highlight.rb` highlights GraphQL and JSON code blocks through
YARD's `html_syntax_highlight_<lang>` hook (YARD only ships Ruby).

The site title in `.yardopts` stays ASCII: YARD 0.9 fails on non-ASCII
`--title` values read from `.yardopts` (`incompatible character encodings`).

## Visual tests

Screenshots of the home page, the API index, one page per GraphQL type kind and
the Ruby client page (desktop and mobile) are captured with Playwright and
uploaded to [Argos](https://argos-ci.com) in CI.

```bash
npm run build
npx playwright install chromium
npm run test:visual
```

## Notes

- The documented schema is the [shared demo schema](https://github.com/graphql-markdown/graphql-markdown/blob/main/tests/e2e/__data__/demo_schema.graphql)
  used by all GraphQL-Markdown demos, loaded from its raw URL at generation time.
- Type names written as inline code in deprecation reasons link to their pages
  ([recipe](https://graphql-markdown.dev/docs/customize/hooks#link-entities-in-deprecation-reasons)).
- `yard server` also works (`bundle exec yard server --reload`) once the pages
  are generated, but the static `site/` output is what gets deployed.
