/// <reference types="vitest/config" />
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import pkg from "./package.json" with { type: "json" };
import lock from "./package-lock.json" with { type: "json" };

declare const process: { env: Record<string, string | undefined> };

// The gateway serves the build from apps/s2i_web/priv/www (s2i_web_static).
// `npm run dev` proxies the API and the WebSocket to a local gateway.
const gateway = process.env.S2I_GATEWAY ?? "http://127.0.0.1:8080";

// Versions for the About page, from the lockfile at build time. "runtime":
// what ends up in the bundle (no dev/devOptional flag); "build": the direct
// devDependencies (compiler, bundler, test tools).
type LockEntry = { version?: string; license?: string; dev?: boolean; devOptional?: boolean };
const packages = lock.packages as Record<string, LockEntry>;
const uiPackages = Object.entries(packages)
  .filter(([path]) => path.startsWith("node_modules/") && !path.slice(13).includes("/node_modules/"))
  .map(([path, e]) => {
    const name = path.slice("node_modules/".length);
    const kind = !e.dev && !e.devOptional ? "runtime" : name in pkg.devDependencies ? "build" : null;
    return { name, version: e.version ?? "", license: e.license ?? "", kind };
  })
  .filter((p) => p.kind !== null)
  .sort((a, b) => a.name.localeCompare(b.name));

export default defineConfig({
  plugins: [react()],
  define: {
    __UI_VERSION__: JSON.stringify(pkg.version),
    __UI_PACKAGES__: JSON.stringify(uiPackages),
  },
  build: {
    outDir: "../apps/s2i_web/priv/www",
    emptyOutDir: true,
  },
  server: {
    proxy: {
      "/api": gateway,
      "/ws": { target: gateway.replace(/^http/, "ws"), ws: true },
    },
  },
  test: {
    environment: "jsdom",
    setupFiles: ["./src/test/setup.ts"],
  },
});
