import { expect, test } from "@playwright/test";
import { argosScreenshot } from "@argos-ci/playwright";

// YARD writes one page per extra file at the site root, named after its
// basename: the YARD preset's flat hierarchy prefixes the kind
// (`objects-project.md` → `file.objects-project.html`).
const page = (name: string) => `/file.${name}.html`;

const pages = [
  ["object", "objects-project", "Project"],
  ["enum", "enums-project-status", "ProjectStatus"],
  ["interface", "interfaces-node", "Node"],
  ["union", "unions-search-result", "SearchResult"],
  ["input", "inputs-create-project-input", "CreateProjectInput"],
  ["scalar", "scalars-date-time", "DateTime"],
  ["query", "queries-projects", "projects"],
  ["mutation", "mutations-create-project", "createProject"],
  ["subscription", "subscriptions-project-changed", "projectChanged"],
  ["directive", "directives-deprecated", "deprecated"],
] as const;

test("home", async ({ page: p }) => {
  const response = await p.goto("/");
  expect(response?.status()).toBe(200);
  await expect(p.locator("#filecontents h1")).toHaveText(
    "Your API, mapped with intent.",
  );
  await argosScreenshot(p, "home");
});

test("API reference index", async ({ page: p }) => {
  await p.goto("/file.index.html");
  await expect(p.locator("#filecontents h2").first()).toHaveText("Queries");
  await argosScreenshot(p, "api-index");
});

for (const [kind, path, title] of pages) {
  test(`page: ${kind}`, async ({ page: p }) => {
    const response = await p.goto(page(path));
    expect(response?.status()).toBe(200);
    await expect(p.locator("#filecontents h1").first()).toHaveText(title);
    await argosScreenshot(p, `page-${kind}`, { element: p.locator("#main") });
  });
}

// The `folder` query and the `Folder` object would share a file name without
// the kind prefix: both pages exist.
test("pages with the same file name do not overwrite each other", async ({
  page: p,
}) => {
  await p.goto(page("queries-folder"));
  await expect(p.locator("#filecontents h1").first()).toHaveText("folder");
  await p.goto(page("objects-folder"));
  await expect(p.locator("#filecontents h1").first()).toHaveText("Folder");
});

// Ruby docs link to GraphQL pages with YARD's `{file:...}` syntax.
test("Ruby client links to the GraphQL reference", async ({ page: p }) => {
  await p.goto("/DemoApi/Client.html");
  const link = p
    .locator(".method_details", { has: p.locator("#projects-instance_method") })
    .locator("a", { hasText: "ProjectConnection" });
  await expect(link.first()).toHaveAttribute(
    "href",
    "../file.objects-project-connection.html",
  );
  await argosScreenshot(p, "ruby-client", { element: p.locator("#main") });
});

// Backticked type names in deprecation reasons link to their page.
test("deprecated type notice links to the replacement", async ({ page: p }) => {
  await p.goto(page("objects-legacy-project"));
  const notice = p.locator(".note.deprecated", { hasText: "Replaced by" });
  await expect(notice).toContainText("Deprecated.");
  await expect(notice.locator("a", { hasText: /^Project$/ })).toHaveAttribute(
    "href",
    "file.objects-project.html",
  );
});

test.describe("dark mode", () => {
  test.use({ colorScheme: "dark" });

  test("home", async ({ page: p }) => {
    await p.goto("/");
    await argosScreenshot(p, "home-dark");
  });

  test("page: object", async ({ page: p }) => {
    await p.goto(page("objects-project"));
    await argosScreenshot(p, "page-object-dark", { element: p.locator("#main") });
  });
});

// Every GraphQL page shows its title. A heading id matching a YARD layout id
// (the `search` query → `id="search"`) used to hide it (yard/kramdown_gfm.rb).
test("every GraphQL page title is visible", async ({ page: p }) => {
  await p.goto("/file_list.html");
  const hrefs = await p
    .locator("#full_list a[href^='file.']:not([href='file.introduction.html'])")
    .evaluateAll((links) => links.map((link) => link.getAttribute("href")));
  expect(hrefs.length).toBeGreaterThan(30);
  for (const href of hrefs) {
    await p.goto(`/${href}`);
    await expect(p.locator("#filecontents h1").first(), href!).toBeVisible();
  }
});

// Breadcrumbs name the GraphQL kind, like YARD's "Class: DemoApi::Client".
test("breadcrumb shows the GraphQL kind", async ({ page: p }) => {
  await p.goto(page("objects-project-event"));
  await expect(p.locator("#menu .title")).toHaveText("Object: ProjectEvent");
  await expect(p).toHaveTitle(/^Object: ProjectEvent/);
  await p.goto(page("queries-search"));
  await expect(p.locator("#menu .title")).toHaveText("Query: search");
});

// Sidebar search lists matches from collapsed groups too.
test("sidebar search finds pages in collapsed groups", async ({ page: p }) => {
  await p.goto("/file_list.html");
  await p.locator("#search-class").fill("ProjectStatus");
  await expect(
    p.locator("#full_list .found a", { hasText: "ProjectStatus" }),
  ).toBeVisible();
});
