// scripts/formatter.mjs
// YARD formatter for GraphQL-Markdown.
//
// YARD renders the generated pages as "extra files" (like a README), so the
// output must be plain Markdown that YARD understands:
// - no YAML front matter: the page title goes in YARD's own `# @title` file
//   metadata, hidden in an HTML comment;
// - links point to the HTML page YARD writes for each file (`file.<name>.html`,
//   all at the site root) instead of the `.md` source;
// - badges and admonitions reuse YARD's `.note` styles, so the GraphQL pages
//   look like the Ruby API pages next to them.
//
// It extends the mdBook preset (plain Markdown, no front matter) and keeps the
// "Link entities in deprecation reasons" recipe used by the other demos:
// https://graphql-markdown.dev/docs/customize/hooks#link-entities-in-deprecation-reasons
import { join } from "node:path";
import { readFile, writeFile } from "node:fs/promises";

import * as preset from "@graphql-markdown/formatters/mdbook";
import { toLink } from "@graphql-markdown/printer-legacy";

// Must match `baseURL` in generate-docs.mjs and the folder under `docs/`.
const BASE_URL = "graphql";

/**
 * Name of the HTML page YARD writes for a generated Markdown file.
 *
 * YARD names extra files after their basename only, so `folder` (query) and
 * `Folder` (object) would both become `file.folder.html`. `yard/extra_file_names.rb`
 * names them after their path instead; this must stay in sync with it.
 * @param {string} path - Page path relative to `docs/`, without extension
 */
export const yardPage = (path) => `file.${path.replaceAll("/", "-")}.html`;

/**
 * Points internal links at YARD's HTML pages.
 * `/graphql/types/objects/project` → `file.graphql-types-objects-project.html`
 */
const formatMDXLink = (link) => {
  const { url } = link;
  if (!url || /^[a-z]+:/i.test(url) || url.startsWith("file.")) {
    return link;
  }
  const [path, anchor] = url.split("#");
  const page = path.replace(/^\.?\//, "").replace(/\.mdx?$/, "");
  if (!page.startsWith(`${BASE_URL}/`)) {
    return link;
  }
  return { ...link, url: yardPage(page) + (anchor ? `#${anchor}` : "") };
};

/**
 * YARD reads `# @key value` lines at the top of an extra file as metadata and
 * strips them, along with the surrounding HTML comment markers.
 */
const formatMDXFrontmatter = (_props, formatted) => {
  const line = formatted?.find((entry) => entry.startsWith("title:"));
  const title = line
    ?.replace(/^title:\s*/, "")
    .replace(/^(["'])(.*)\1$/, "$2")
    .trim();
  return title ? `<!--\n# @title ${title}\n-->\n` : "";
};

/**
 * Badges use YARD's inline `.note.title` labels (like `readonly` on attributes).
 */
const formatMDXBadge = ({ text }) => {
  const label = String(text);
  const variant = /deprecated/i.test(label) ? " deprecated" : "";
  return `<span class="note title${variant}">${label}</span>`;
};

/**
 * Admonitions use YARD's `.note` boxes (as `@note` / `@deprecated` tags do).
 * `markdown="1"` lets kramdown parse the Markdown inside the HTML block.
 */
const formatMDXAdmonition = (admonition) => {
  const { title, type } = admonition;
  const text =
    title?.toLowerCase() === "deprecated" && admonition.text
      ? linkEntities(admonition.text)
      : admonition.text;
  const variant =
    /deprecated/i.test(title ?? "") || ["warning", "danger"].includes(type)
      ? "deprecated"
      : type === "caution"
        ? "todo"
        : "";
  const label = title?.trim() || type.charAt(0).toUpperCase() + type.slice(1);
  return `\n\n<div class="note ${variant}" markdown="1">\n\n**${label}.** ${text.trim()}\n\n</div>\n\n`;
};

// Pages render concurrently, so this may hold another page's options: only read
// settings shared by every page (schema, basePath, hierarchy, formatMDXLink).
let printOptions;

/**
 * Hook that captures the resolved print options before each page is printed.
 */
const beforePrintTypeHook = (event) => {
  printOptions = event.data.options;
};

/**
 * Replaces inline code names matching a schema type with a link to its page.
 */
const linkEntities = (text) => {
  const schema = printOptions?.schema;
  const rootTypes = [
    schema?.getQueryType(),
    schema?.getMutationType(),
    schema?.getSubscriptionType(),
  ];

  return text.replaceAll(/`([_A-Za-z][_0-9A-Za-z]*)`/g, (match, name) => {
    const type = schema?.getType(name);
    if (!type || name.startsWith("__") || rootTypes.includes(type)) {
      return match;
    }
    const { url } = formatMDXLink(toLink(type, name, undefined, printOptions));
    return url === "#" ? match : `[\`${name}\`](${url})`;
  });
};

/**
 * Moves the page sections up one heading level (`### Fields` → `## Fields`).
 *
 * The printer starts sections at `###`; YARD's table of contents nests by
 * level, so a missing `##` level renders as an empty "1. 1." entry.
 */
const raiseHeadings = (content) => {
  let inFence = false;
  return content
    .split("\n")
    .map((line) => {
      if (/^(```|~~~)/.test(line)) {
        inFence = !inFence;
      }
      return !inFence && /^#{3,6} /.test(line) ? line.slice(1) : line;
    })
    .join("\n");
};

const afterRenderTypeEntitiesHook = async (event) => {
  const { filePath } = event.data;
  await writeFile(filePath, raiseHeadings(await readFile(filePath, "utf8")));
};

const SECTIONS = [
  ["operations", "Queries"],
  ["operations", "Mutations"],
  ["operations", "Subscriptions"],
  ["types", "Objects"],
  ["types", "Interfaces"],
  ["types", "Unions"],
  ["types", "Inputs"],
  ["types", "Enums"],
  ["types", "Scalars"],
  ["types", "Directives"],
];

/**
 * Writes `docs/graphql/index.md`, the API reference home page, once all pages
 * are rendered. YARD's file list is flat, so this page groups the entries by
 * kind (what mdBook's `SUMMARY.md` does in the mdBook preset).
 */
const afterRenderFilesHook = async (event) => {
  const { outputDir, pages } = event.data;
  const entries = pages
    .flat()
    .filter((page) => page && typeof page === "object")
    .map(({ category, filePath, name }) => {
      const path = filePath
        .slice(outputDir.length + 1)
        .split(/[\\/]/)
        .join("/")
        .replace(/\.mdx?$/, "");
      return { category, name, url: yardPage(`${BASE_URL}/${path}`) };
    });

  const lines = [
    "<!--",
    "# @title GraphQL API Reference",
    "-->",
    "",
    "# GraphQL API Reference",
    "",
    "Every type and operation of the demo schema, generated by",
    "[GraphQL-Markdown](https://graphql-markdown.dev) and rendered by YARD",
    "next to the Ruby client documentation.",
    "",
  ];

  for (const [, category] of SECTIONS) {
    const items = entries
      .filter((entry) => entry.category === category)
      .sort((a, b) => a.name.localeCompare(b.name));
    if (items.length === 0) {
      continue;
    }
    lines.push(`## ${category}`, "");
    for (const { name, url } of items) {
      lines.push(`- [\`${name}\`](${url})`);
    }
    lines.push("");
  }

  await writeFile(join(outputDir, "index.md"), lines.join("\n"));
};

// Drop the preset factory and its link hook (it rewrites links to relative
// `.md` paths, which YARD does not resolve).
const {
  createMDXFormatter,
  default: _default,
  afterRenderTypeEntitiesHook: _relativeLinks,
  afterRenderFilesHook: _summary,
  ...formatter
} = preset;

export default {
  ...formatter,
  mdxExtension: ".md",
  afterRenderFilesHook,
  afterRenderTypeEntitiesHook,
  beforePrintTypeHook,
  formatMDXAdmonition,
  formatMDXBadge,
  formatMDXFrontmatter,
  formatMDXLink,
};
