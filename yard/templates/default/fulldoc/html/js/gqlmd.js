// Moves YARD's table of contents under the page title, as a one-line list of
// the page sections (YARD floats it at the top right, with every heading level).
(() => {
	function inlineToc() {
		const toc = document.querySelector("#toc");
		const title = document.querySelector("#filecontents h1");
		if (!toc || !title || toc.classList.contains("gqlmd-toc")) return;
		if (document.querySelector(".gqlmd-landing")) {
			toc.remove();
			return;
		}

		toc.classList.add("gqlmd-toc");
		toc.classList.remove("hidden");
		toc.querySelector(".title")?.remove();
		toc.querySelectorAll("ol ol").forEach((list) => list.remove());
		toc.setAttribute("aria-label", "On this page");
		title.after(toc);
	}

	function ready(callback) {
		if (document.readyState === "loading") {
			document.addEventListener("DOMContentLoaded", callback, { once: true });
		} else {
			callback();
		}
	}

	// On small screens the docs list opens over the page; YARD keeps it open
	// after an in-place navigation. Its own Escape handler closes it.
	function closeMobileNav() {
		window.postMessage("navEscape", "*");
	}

	// app.js builds the TOC in `window.__app`, run on load and again after each
	// in-place page navigation: run after it every time.
	const app = window.__app;
	if (typeof app === "function") {
		window.__app = (options) => {
			app(options);
			ready(inlineToc);
			closeMobileNav();
		};
	}
	ready(inlineToc);
})();
