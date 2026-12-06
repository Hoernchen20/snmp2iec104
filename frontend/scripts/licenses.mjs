// Writes the license texts of the packages bundled into the web UI (the
// runtime packages of package-lock.json) next to the build, as
// apps/s2i_web/priv/www/THIRD-PARTY-LICENSES.txt. Run after vite build
// (npm run build), which empties the output directory.
import { existsSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const root = new URL("..", import.meta.url).pathname;
const out = join(root, "../apps/s2i_web/priv/www/THIRD-PARTY-LICENSES.txt");
const lock = JSON.parse(readFileSync(join(root, "package-lock.json"), "utf8"));

const sections = Object.entries(lock.packages)
  .filter(([path, e]) => path.startsWith("node_modules/") && !e.dev && !e.devOptional)
  .map(([path, e]) => {
    const name = path.slice(path.lastIndexOf("node_modules/") + "node_modules/".length);
    const dir = join(root, path);
    const file = existsSync(dir)
      ? readdirSync(dir).find((f) => /^(licen[cs]e|copying)(\.|$)/i.test(f))
      : undefined;
    if (!file) throw new Error(`no license file for ${name} in ${dir}`);
    const text = readFileSync(join(dir, file), "utf8").trim();
    return `${name} ${e.version} (${e.license})\n${"-".repeat(72)}\n\n${text}\n`;
  })
  .sort();

writeFileSync(
  out,
  "Third-party software bundled into the snmp2iec104 web UI\n\n" + sections.join("\n\n"),
);
console.log(`${sections.length} license texts written to ${out}`);
