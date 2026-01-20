import express from "express";
import { readFile } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const args = process.argv.slice(2);
const portIndex = args.indexOf("--port");
const portFromArgs = portIndex !== -1 ? Number(args[portIndex + 1]) : undefined;
const PORT = Number.isFinite(portFromArgs)
  ? portFromArgs
  : process.env.PORT
    ? Number(process.env.PORT)
    : 4010;
const REGISTRY_PATH = path.join(__dirname, "..", "registry.json");
const CACHE_TTL_MS = 60 * 1000;

let cachedRegistry = null;
let cacheExpiresAt = 0;

async function loadRegistry() {
  const now = Date.now();
  if (cachedRegistry && now < cacheExpiresAt) return cachedRegistry;

  const raw = await readFile(REGISTRY_PATH, "utf8");
  const parsed = JSON.parse(raw);
  cachedRegistry = parsed;
  cacheExpiresAt = now + CACHE_TTL_MS;
  return parsed;
}

const app = express();

app.get("/secret/registry.json", async (_req, res) => {
  try {
    const registry = await loadRegistry();
    res.set("Cache-Control", "public, max-age=60");
    res.json(registry);
  } catch (error) {
    console.error("Failed to load registry.json", error);
    res.status(500).json({ error: "registry_load_failed" });
  }
});

app.get("/health", (_req, res) => {
  res.set("Cache-Control", "no-store");
  res.json({ status: "ok", service: "mrdj-registry" });
});

app.listen(PORT, "127.0.0.1", () => {
  console.error(`mrdj-registry running on http://127.0.0.1:${PORT}`);
});
