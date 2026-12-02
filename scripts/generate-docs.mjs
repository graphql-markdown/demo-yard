import { rmSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

import { runGraphQLMarkdown } from "@graphql-markdown/cli";

import { decorators } from "./decorators.mjs";

// Absolute URL: relative formatter paths resolve against the wrong directory.
const formatter = pathToFileURL(resolve("./scripts/formatter.mjs")).href;

rmSync(resolve("./docs/graphql"), { force: true, recursive: true });

await runGraphQLMarkdown(
  {
    schema: "https://raw.githubusercontent.com/graphql-markdown/graphql-markdown/main/tests/e2e/__data__/demo_schema.graphql",
    rootPath: "./docs",
    // Must match BASE_URL in scripts/formatter.mjs.
    baseURL: "graphql",
    formatter,
    loaders: {
      UrlLoader: "@graphql-tools/url-loader",
    },
    decorators,
    // The API home page is written by the formatter (afterRenderFilesHook).
    homepage: false,
    force: true,
    telemetry: false,
    docOptions: {
      sectionHeaderId: false,
    },
  },
  {},
);
