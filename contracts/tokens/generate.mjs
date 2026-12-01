// Generates platform files from contracts/tokens/brand.json.
// Usage (from the repository root): node contracts/tokens/generate.mjs
// CI runs it and fails if the generated files differ from the committed ones.
import { readFileSync, writeFileSync, mkdirSync, copyFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const t = JSON.parse(readFileSync(join(root, "contracts/tokens/brand.json"), "utf8"));
const header = "GENERATED from contracts/tokens/brand.json by contracts/tokens/generate.mjs. Do not edit.";

const camel = (...parts) =>
  parts
    .map((p, i) => String(p))
    .map((p, i) => (i === 0 ? p : p.charAt(0).toUpperCase() + p.slice(1)))
    .join("");
const kebab = (...parts) =>
  parts.map((p) => String(p).replace(/([a-z])([A-Z])/g, "$1-$2").toLowerCase()).join("-");

function write(path, content) {
  const full = join(root, path);
  mkdirSync(dirname(full), { recursive: true });
  writeFileSync(full, content.replace(/\r\n/g, "\n"));
  console.log("wrote", path);
}

// Dart
let dart = `// ${header}\n// ignore_for_file: constant_identifier_names\n\nimport 'dart:ui';\n\nabstract final class RiseColors {\n`;
for (const [group, values] of Object.entries(t.color)) {
  for (const [name, hex] of Object.entries(values)) {
    const id = /^\d/.test(name) ? camel(group, name) : camel(group, name);
    dart += `  static const Color ${id} = Color(0xFF${hex.slice(1).toUpperCase()});\n`;
  }
}
dart += `}\n\nabstract final class RiseFontSize {\n`;
for (const [name, v] of Object.entries(t.font.size)) dart += `  static const double ${name} = ${v};\n`;
dart += `}\n\nabstract final class RiseSpace {\n`;
for (const [name, v] of Object.entries(t.space)) dart += `  static const double ${name} = ${v};\n`;
dart += `}\n\nabstract final class RiseRadius {\n`;
for (const [name, v] of Object.entries(t.radius)) dart += `  static const double ${name} = ${v};\n`;
dart += `}\n\n/// Control heights per audience (buttons, fields), in logical pixels.\nabstract final class RiseControl {\n`;
for (const [name, v] of Object.entries(t.control)) dart += `  static const double ${name} = ${v};\n`;
dart += `}\n\n/// Motion durations in milliseconds.\nabstract final class RiseMotion {\n`;
for (const [name, v] of Object.entries(t.motion)) dart += `  static const int ${name} = ${v};\n`;
dart += `}\n\nconst String riseFontFamily = '${t.font.family}';\n`;
write("apps/mobile/packages/rise_design/lib/src/tokens.g.dart", dart);

// CSS
let css = `/* ${header} */\n\n`;
for (const [weight, file] of Object.entries(t.font.files)) {
  css += `@font-face {\n  font-family: "${t.font.family}";\n  font-weight: ${weight};\n  font-display: swap;\n  src: url("./fonts/${file}.woff2") format("woff2");\n}\n\n`;
}
css += `:root {\n`;
for (const [group, values] of Object.entries(t.color)) {
  for (const [name, hex] of Object.entries(values)) css += `  --rise-color-${kebab(group, name)}: ${hex};\n`;
}
for (const [name, v] of Object.entries(t.font.size)) css += `  --rise-font-size-${kebab(name)}: ${v}px;\n`;
for (const [name, v] of Object.entries(t.space)) css += `  --rise-space-${kebab(name)}: ${v}px;\n`;
for (const [name, v] of Object.entries(t.radius)) css += `  --rise-radius-${kebab(name)}: ${v}px;\n`;
for (const [name, v] of Object.entries(t.control)) css += `  --rise-control-${kebab(name)}: ${v}px;
`;
for (const [name, v] of Object.entries(t.motion)) css += `  --rise-motion-${kebab(name)}: ${v}ms;
`;
css += `  --rise-font-family: "${t.font.family}", "Segoe UI", system-ui, sans-serif;\n}\n`;
write("apps/web/packages/ui/src/tokens.css", css);

// Font files: TTF for Flutter, WOFF2 for web
const fontsDir = join(root, "contracts/tokens/fonts");
for (const file of Object.values(t.font.files)) {
  for (const [ext, target] of [["ttf", "apps/mobile/packages/rise_design/fonts"], ["woff2", "apps/web/packages/ui/src/fonts"]]) {
    mkdirSync(join(root, target), { recursive: true });
    copyFileSync(join(fontsDir, `${file}.${ext}`), join(root, target, `${file}.${ext}`));
  }
}
console.log("copied fonts");
