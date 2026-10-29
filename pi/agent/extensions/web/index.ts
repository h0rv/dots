import { mkdtemp, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import {
  DEFAULT_MAX_BYTES,
  DEFAULT_MAX_LINES,
  formatSize,
  truncateHead,
} from "@earendil-works/pi-coding-agent";
import { Defuddle } from "defuddle/node";
import { parseHTML } from "linkedom";
import { Type } from "typebox";

const TIMEOUT_MS = 30_000;
const USER_AGENT =
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Safari/537.36";

async function toMarkdown(response: Response, url: string): Promise<string> {
  const contentType = response.headers.get("content-type") ?? "";
  const body = await response.text();
  if (!contentType.includes("html")) return body;

  const { document } = parseHTML(body);
  const result = await Defuddle(document, url, { markdown: true });
  const header = [result.title && `# ${result.title}`, `Source: ${url}`].filter(Boolean).join("\n");
  return `${header}\n\n${result.content}`;
}

export default function (pi: ExtensionAPI) {
  pi.registerTool({
    name: "web_fetch",
    label: "Web Fetch",
    description: `Fetch a URL and return its main content as Markdown, converted locally. HTML pages are cleaned with defuddle; plain text, Markdown and JSON are returned as is. Output is truncated to ${DEFAULT_MAX_LINES} lines or ${formatSize(DEFAULT_MAX_BYTES)}; the full text is saved to a temp file.`,
    parameters: Type.Object({
      url: Type.String({ description: "The http(s) URL to fetch" }),
    }),

    async execute(_toolCallId, params, signal) {
      const url = new URL(params.url);
      if (url.protocol !== "http:" && url.protocol !== "https:") {
        throw new Error(`Only http and https URLs are supported: ${params.url}`);
      }

      const timeout = AbortSignal.timeout(TIMEOUT_MS);
      const response = await fetch(url, {
        headers: {
          "user-agent": USER_AGENT,
          accept: "text/html,text/markdown,text/plain;q=0.9,*/*;q=0.5",
        },
        redirect: "follow",
        signal: signal ? AbortSignal.any([signal, timeout]) : timeout,
      });
      if (!response.ok)
        throw new Error(`HTTP ${response.status} ${response.statusText} for ${response.url}`);

      const contentType = response.headers.get("content-type") ?? "";
      if (!/html|text|json|xml|markdown/.test(contentType)) {
        throw new Error(`Unsupported content type "${contentType}" for ${response.url}`);
      }

      const markdown = await toMarkdown(response, response.url);
      const truncation = truncateHead(markdown, {
        maxLines: DEFAULT_MAX_LINES,
        maxBytes: DEFAULT_MAX_BYTES,
      });
      let text = truncation.content;

      if (truncation.truncated) {
        const file = join(await mkdtemp(join(tmpdir(), "pi-web-fetch-")), "page.md");
        await writeFile(file, markdown, "utf8");
        text += `\n\n[Truncated: showing ${truncation.outputLines} of ${truncation.totalLines} lines. Full page saved to: ${file}]`;
      }

      return { content: [{ type: "text", text }], details: { url: response.url, contentType } };
    },
  });
}
